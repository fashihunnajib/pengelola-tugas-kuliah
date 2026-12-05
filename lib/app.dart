import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pengelola_tugas_kuliah/core/theme/app_theme.dart';
import 'package:pengelola_tugas_kuliah/viewmodels/theme_viewmodel.dart';
import 'package:pengelola_tugas_kuliah/views/shell/main_shell.dart';

class TugasKuliahApp extends StatelessWidget {
  const TugasKuliahApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<ThemeViewModel, ThemeMode>((v) => v.mode);
    return MaterialApp(
      title: 'Pengelola Tugas Kuliah',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: const MainShell(),
    );
  }
}
