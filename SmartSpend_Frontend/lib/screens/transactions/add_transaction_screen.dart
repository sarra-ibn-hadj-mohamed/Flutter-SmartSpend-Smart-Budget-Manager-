import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _labelCtrl   = TextEditingController();
  final _amountCtrl  = TextEditingController();

  String _type             = 'expense';   // expense ou income
  String _selectedCategory = 'Divers';
  String _date             = DateTime.now().toString().substring(0, 10);
  bool _isClassifying      = false;        // true pendant l'appel IA
  double _confidence       = 0;

  @override
  void dispose() {
    _labelCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  // Appel IA quand le libellé change (après 500ms)
  Future<void> _classifyLabel(String label) async {
    if (label.length < 3) return;
    setState(() => _isClassifying = true);

    final result =
        await ref.read(transactionProvider.notifier).classify(label);

    setState(() {
      _selectedCategory = result['category'] ?? 'Divers';
      _confidence       = (result['confidence'] ?? 0).toDouble();
      _isClassifying    = false;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(transactionProvider.notifier).addTransaction(
      label:    _labelCtrl.text.trim(),
      amount:   double.parse(_amountCtrl.text),
      type:     _type,
      date:     _date,
      category: _selectedCategory,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Transaction ajoutée !'),
          backgroundColor: AppTheme.secondary,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transactionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle transaction')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Type : Dépense ou Revenu ──
              const Text('Type', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  _typeButton('Dépense', 'expense', AppTheme.error),
                  const SizedBox(width: 12),
                  _typeButton('Revenu', 'income', AppTheme.secondary),
                ],
              ),
              const SizedBox(height: 20),

              // ── Libellé (classification IA automatique) ──
              CustomTextField(
                label: 'Libellé',
                hint: 'Ex: Carrefour, Uber, Netflix...',
                controller: _labelCtrl,
                onChanged: _classifyLabel,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Libellé requis' : null,
              ),
              const SizedBox(height: 8),

              // Résultat de la classification IA
              if (_isClassifying)
                const Row(
                  children: [
                    SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                    SizedBox(width: 8),
                    Text('Classification en cours...'),
                  ],
                )
              else if (_confidence > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.auto_awesome,
                          color: AppTheme.primary, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'IA suggère : $_selectedCategory (${(_confidence * 100).toStringAsFixed(0)}%)',
                        style: const TextStyle(color: AppTheme.primary),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),

              // ── Montant ──
              CustomTextField(
                label: 'Montant (TND)',
                controller: _amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                prefixIcon: const Icon(Icons.attach_money),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Montant requis';
                  if (double.tryParse(v) == null) return 'Montant invalide';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // ── Catégorie (modifiable manuellement) ──
              const Text('Catégorie',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                items: AppConstants.categories.map((cat) {
                  final emoji = AppConstants.categoryEmoji[cat] ?? '📦';
                  return DropdownMenuItem(
                    value: cat,
                    child: Text('$emoji $cat'),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedCategory = v!),
              ),
              const SizedBox(height: 16),

              // ── Date ──
              const Text('Date', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2024),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setState(() {
                      _date = picked.toString().substring(0, 10);
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: AppTheme.primary),
                      const SizedBox(width: 12),
                      Text(_date),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // ── Bouton soumettre ──
              ElevatedButton(
                onPressed: state.isLoading ? null : _submit,
                child: state.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Ajouter la transaction'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Bouton de sélection du type
  Widget _typeButton(String label, String value, Color color) {
    final isSelected = _type == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _type = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.white,
            border: Border.all(color: color),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
