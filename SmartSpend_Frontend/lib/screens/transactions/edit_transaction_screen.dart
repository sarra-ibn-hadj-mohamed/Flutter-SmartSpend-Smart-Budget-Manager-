import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';

class EditTransactionScreen extends ConsumerStatefulWidget {
  final TransactionModel transaction;
  const EditTransactionScreen({super.key, required this.transaction});

  @override
  ConsumerState<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends ConsumerState<EditTransactionScreen> {
  final _formKey    = GlobalKey<FormState>();
  late final TextEditingController _labelCtrl;
  late final TextEditingController _amountCtrl;
  late String _type;
  late String _selectedCategory;
  late String _date;

  @override
  void initState() {
    super.initState();
    // Pré-remplir avec les données existantes
    _labelCtrl        = TextEditingController(text: widget.transaction.label);
    _amountCtrl       = TextEditingController(text: widget.transaction.amount.toString());
    _type             = widget.transaction.type;
    _selectedCategory = widget.transaction.category;
    _date             = widget.transaction.date;
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(transactionProvider.notifier).updateTransaction(
      id:       widget.transaction.id,
      label:    _labelCtrl.text.trim(),
      amount:   double.parse(_amountCtrl.text),
      type:     _type,
      category: _selectedCategory,
      date:     _date,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Transaction modifiée !'), backgroundColor: AppTheme.secondary),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transactionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Modifier la transaction')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type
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

              // Libellé
              CustomTextField(
                label: 'Libellé',
                controller: _labelCtrl,
                validator: (v) => v == null || v.isEmpty ? 'Libellé requis' : null,
              ),
              const SizedBox(height: 16),

              // Montant
              CustomTextField(
                label: 'Montant (TND)',
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                prefixIcon: const Icon(Icons.attach_money),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Montant requis';
                  if (double.tryParse(v) == null) return 'Montant invalide';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Catégorie
              const Text('Catégorie', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  filled: true, fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: AppConstants.categories.map((cat) {
                  final emoji = AppConstants.categoryEmoji[cat] ?? '📦';
                  return DropdownMenuItem(value: cat, child: Text('$emoji $cat'));
                }).toList(),
                onChanged: (v) => setState(() => _selectedCategory = v!),
              ),
              const SizedBox(height: 16),

              // Date
              const Text('Date', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.tryParse(_date) ?? DateTime.now(),
                    firstDate: DateTime(2024),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setState(() => _date = picked.toString().substring(0, 10));
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(children: [
                    const Icon(Icons.calendar_today, color: AppTheme.primary),
                    const SizedBox(width: 12),
                    Text(_date),
                  ]),
                ),
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: state.isLoading ? null : _submit,
                child: state.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Sauvegarder'),
              ),
            ],
          ),
        ),
      ),
    );
  }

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
          child: Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(color: isSelected ? Colors.white : color, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
