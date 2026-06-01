import 'package:flutter/material.dart';

// Champ de texte réutilisable avec validation
class CustomTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final void Function(String)? onChanged;

  const CustomTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.suffixIcon,
    this.prefixIcon,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller:   controller,
      obscureText:  obscureText,
      keyboardType: keyboardType,
      onChanged:    onChanged,
      validator:    validator,
      decoration: InputDecoration(
        labelText:   label,
        hintText:    hint,
        suffixIcon:  suffixIcon,
        prefixIcon:  prefixIcon,
      ),
    );
  }
}
