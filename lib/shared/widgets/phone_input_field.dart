// lib/shared/widgets/phone_input_field.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';

class PhoneInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final String? Function(String?)? validator;

  const PhoneInputField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(12),
            _PhoneNumberFormatter(),
          ],
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/niger_flag.png',
                    width: 24,
                    height: 16,
                    errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.flag, size: 16),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    '+227',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 20,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    color: Colors.grey.shade300,
                  ),
                ],
              ),
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }
}

class _PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final text = newValue.text.replaceAll(RegExp(r'\D'), '');

    if (text.length <= 2) {
      return newValue.copyWith(text: text);
    } else if (text.length <= 4) {
      return newValue.copyWith(
        text: '${text.substring(0, 2)} ${text.substring(2)}',
        selection: TextSelection.collapsed(offset: text.length + 1),
      );
    } else if (text.length <= 6) {
      return newValue.copyWith(
        text: '${text.substring(0, 2)} ${text.substring(2, 4)} ${text.substring(4)}',
        selection: TextSelection.collapsed(offset: text.length + 2),
      );
    } else {
      return newValue.copyWith(
        text: '${text.substring(0, 2)} ${text.substring(2, 4)} ${text.substring(4, 6)} ${text.substring(6, 8)}',
        selection: TextSelection.collapsed(offset: text.length + 3),
      );
    }
  }
}