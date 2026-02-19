import '../config/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        actions: [
          IconButton(
            icon: Icon(themeProvider.themeMode == ThemeMode.light 
              ? Icons.dark_mode 
              : Icons.light_mode),
            onPressed: () => themeProvider.toggleTheme(),
          ),
        ],
      ),
      body: const Center(
        child: Text("¡Bienvenido al sistema!", style: TextStyle(fontSize: 18)),
      ),
    );
  }
}