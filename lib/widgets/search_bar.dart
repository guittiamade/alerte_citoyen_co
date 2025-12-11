import 'package:flutter/material.dart';

class CustomSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFilterPressed;
  final bool showFilter;
  final double elevation;
  final EdgeInsetsGeometry? padding;

  const CustomSearchBar({
    Key? key,
    required this.controller,
    this.hintText = 'Rechercher...',
    this.onChanged,
    this.onFilterPressed,
    this.showFilter = true,
    this.elevation = 2,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Material(
        elevation: elevation,
        borderRadius: BorderRadius.circular(12),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          style: theme.textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: theme.textTheme.bodyLarge?.copyWith(
              color: theme.hintColor,
            ),
            prefixIcon: const Icon(Icons.search),
            suffixIcon: showFilter
                ? IconButton(
                    icon: const Icon(Icons.filter_list),
                    onPressed: onFilterPressed,
                  )
                : null,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: theme.colorScheme.surface,
          ),
        ),
      ),
    );
  }
}
