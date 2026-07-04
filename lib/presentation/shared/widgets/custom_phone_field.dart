import 'package:flutter/material.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import '../../../../config/theme/colors.dart';

class CustomPhoneField extends StatefulWidget {
  final String label;
  final String? initialValue;
  final String initialCountryCode;
  final void Function(PhoneNumber)? onChanged;
  final String? Function(String?)? validator;

  const CustomPhoneField({
    super.key,
    required this.label,
    this.initialValue,
    this.initialCountryCode = 'BO',
    this.onChanged,
    this.validator,
  });

  @override
  State<CustomPhoneField> createState() => _CustomPhoneFieldState();
}

class _CustomPhoneFieldState extends State<CustomPhoneField> {
  PhoneNumber? _initialNumber;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialNumber();
  }

  Future<void> _loadInitialNumber() async {
    if (widget.initialValue != null && widget.initialValue!.trim().isNotEmpty) {
      try {
        final number = await PhoneNumber.getRegionInfoFromPhoneNumber(
          widget.initialValue!,
          widget.initialCountryCode,
        );
        if (mounted) {
          setState(() {
            _initialNumber = number;
            _isLoading = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _initialNumber = PhoneNumber(isoCode: widget.initialCountryCode);
            _isLoading = false;
          });
        }
      }
    } else {
      if (mounted) {
        setState(() {
          _initialNumber = PhoneNumber(isoCode: widget.initialCountryCode);
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 6),
            const SizedBox(
              height: 50,
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
        ),
      );
    }

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
    );

    final errorBorder = border.copyWith(
      borderSide: const BorderSide(color: Colors.red, width: 1.5),
    );

    final focusedBorder = border.copyWith(
      borderSide: const BorderSide(color: AppColors.primary, width: 2),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 6),
          InternationalPhoneNumberInput(
            onInputChanged: widget.onChanged,
            validator: widget.validator,
            initialValue: _initialNumber,
            formatInput: true,
            selectorConfig: const SelectorConfig(
              selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
              useEmoji: false,
              setSelectorButtonAsPrefixIcon: true,
              leadingPadding: 16,
            ),
            textStyle: const TextStyle(fontSize: 15),
            inputDecoration: InputDecoration(
              filled: true,
              fillColor: Theme.of(context).cardColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: border,
              enabledBorder: border,
              focusedBorder: focusedBorder,
              errorBorder: errorBorder,
              focusedErrorBorder: errorBorder,
            ),
          ),
        ],
      ),
    );
  }
}
