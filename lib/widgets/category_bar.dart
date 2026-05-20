import 'package:flutter/material.dart';
import '../app_theme.dart';

class CategoryBar extends StatelessWidget {
  final List<String> categories;
  final int active;
  final Function(int) onTap;

  const CategoryBar({
    super.key,
    required this.categories,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: categories.length,
        itemBuilder: (context, i) {
          final selected = i == active;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    selected ? AppTheme.green : Colors.white,
                side: BorderSide(color: AppTheme.border, width: 2),
                textStyle: const TextStyle(fontSize: 18),
              ),
              onPressed: () => onTap(i),
              child: Text(
                categories[i],
                style: TextStyle(
                  color: selected ? Colors.white : Colors.black,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
