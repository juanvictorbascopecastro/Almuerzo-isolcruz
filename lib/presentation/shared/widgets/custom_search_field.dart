import 'package:flutter/material.dart';

class CustomSearchField extends StatefulWidget {
  final String hintText;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;

  const CustomSearchField({
    super.key,
    this.hintText = 'Buscar...',
    this.onChanged,
    this.controller,
  });

  @override
  State<CustomSearchField> createState() => _CustomSearchFieldState();
}

class _CustomSearchFieldState extends State<CustomSearchField> {
  late TextEditingController _controller;
  bool _showClear = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_onTextChanged);
    _showClear = _controller.text.isNotEmpty;
  }

  void _onTextChanged() {
    if (mounted) {
      setState(() {
        _showClear = _controller.text.isNotEmpty;
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: TextStyle(
          color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
        ),
        prefixIcon: Icon(
          Icons.search,
          color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
        ),
        suffixIcon: _showClear 
          ? IconButton(
              icon: const Icon(Icons.clear, size: 20),
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
              onPressed: () {
                _controller.clear();
                if (widget.onChanged != null) {
                  widget.onChanged!('');
                }
              },
            )
          : null,
        filled: true,
        fillColor: isDark ? Colors.grey.shade900 : Colors.grey.shade200,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).primaryColor, 
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
