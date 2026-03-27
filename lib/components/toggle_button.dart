import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'appcolors.dart';

class Mode extends StatelessWidget {
  const Mode({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          IconButton(
            onPressed: () => context.read<ThemeController>().toggleTheme(),
            icon: Icon(theme.isDarkMode ? Icons.sunny : Icons.dark_mode),
          ),
        ],
      ),
    );
  }
}
