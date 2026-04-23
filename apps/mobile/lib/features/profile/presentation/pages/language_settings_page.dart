import 'package:flutter/material.dart';

import '../../../../shared/widgets/dark_scaffold.dart';

class LanguageSettingsPage extends StatelessWidget {
  const LanguageSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    const items = ['简体中文', '繁體中文', 'English', '日本語'];

    return DarkScaffold(
      title: '语言',
      child: Column(
        children: items.map((item) {
          final selected = item == '简体中文';
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFF3A381C)
                    : const Color(0xFF232323),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color:
                      selected ? const Color(0xFFD7FF2F) : Colors.transparent,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (selected)
                    const Icon(Icons.check, color: Colors.white, size: 22),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
