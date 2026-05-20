import 'package:flutter/material.dart';
import '../app_theme.dart';

class CategoryRow extends StatelessWidget {
  final List<String> categories;
  final int selected;
  final Function(int) onSelect;
  final ScrollController controller;

  const CategoryRow({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelect,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: Row(
        children: [
          _arrow(Icons.chevron_left, -240),
          Expanded(
            child: ListView.builder(
              controller: controller,
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, i) {
                final active = i == selected;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: _HoverableCategory(
                    text: categories[i],
                    active: active,
                    onTap: () => onSelect(i),
                  ),
                );
              },
            ),
          ),
          _arrow(Icons.chevron_right, 240),
        ],
      ),
    );
  }

  Widget _arrow(IconData icon, double delta) {
    return IconButton(
      iconSize: 36,
      icon: Icon(icon),
      onPressed: () => controller.animateTo(
        controller.offset + delta,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      ),
    );
  }
}

class _HoverableCategory extends StatefulWidget {
  final String text;
  final bool active;
  final VoidCallback onTap;

  const _HoverableCategory({
    required this.text,
    required this.active,
    required this.onTap,
  });

  @override
  State<_HoverableCategory> createState() => _HoverableCategoryState();
}

class _HoverableCategoryState extends State<_HoverableCategory> {
  bool hovering = false;

  @override
  Widget build(BuildContext context) {
    final isGreen = widget.active || hovering;

    return MouseRegion(
      onEnter: (_) => setState(() => hovering = true),
      onExit: (_) => setState(() => hovering = false),
      child: InkWell(
        onTap: widget.onTap,
        child: Container(
          width: 220,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: widget.active ? AppTheme.green : Colors.white,
            borderRadius:
                BorderRadius.circular(AppTheme.cardRadius),
            border: Border.all(
              color: isGreen ? AppTheme.green : AppTheme.border,
              width: 2,
            ),
          ),
          child: Text(
            widget.text,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: widget.active ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}