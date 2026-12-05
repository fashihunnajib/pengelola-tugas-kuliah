import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pengelola_tugas_kuliah/app.dart';
import 'package:pengelola_tugas_kuliah/viewmodels/theme_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeVm = ThemeViewModel();
  await themeVm.loadTheme();

  runApp(
    ChangeNotifierProvider.value(
      value: themeVm,
      child: const TugasKuliahApp(),
    ),
  );
}
