import 'package:flamingo/app/theme/app_colors.dart';
import 'package:flutter/material.dart';

class TextFieldWigdet extends StatelessWidget {
   final TextEditingController controller;
    final String hint;
    final IconData icon;
    final String? Function(String?)? validator;
    final TextInputType? keyboardType ;
    final TextDirection? textDirection;
  
  const TextFieldWigdet({super.key, required this.controller, required this.hint, required this.icon, this.validator, this.textDirection,  this.keyboardType});

  @override
  Widget build(BuildContext context) {
   
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textDirection: textDirection,
      textAlign: textDirection == TextDirection.ltr
          ? TextAlign.left
          : TextAlign.right,
      style: const TextStyle(
        fontSize: 14,
        color: AppColors.primary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(
          icon,
          color: AppColors.textSecondary,
          size: 21,
        ),
        hintStyle: const TextStyle(
          fontSize: 12,
          color: AppColors.textSecondary,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: AppColors.secondary,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: AppColors.danger,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: AppColors.danger,
            width: 1.5,
          ),
        ),
      ),
    );
  }
  }
