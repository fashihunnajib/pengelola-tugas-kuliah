import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'package:pengelola_tugas_kuliah/app.dart';
import 'package:pengelola_tugas_kuliah/data/database/database_helper.dart';
import 'package:pengelola_tugas_kuliah/data/repositories/sqlite_course_repository.dart';
import 'package:pengelola_tugas_kuliah/data/repositories/sqlite_task_repository.dart';
import 'package:pengelola_tugas_kuliah/viewmodels/course_viewmodel.dart';
import 'package:pengelola_tugas_kuliah/viewmodels/task_viewmodel.dart';
import 'package:pengelola_tugas_kuliah/viewmodels/theme_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Konfigurasi SQLite sesuai platform.
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  } else if (defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final database = DatabaseHelper.instance;

  final themeVm = ThemeViewModel();
  await themeVm.loadTheme();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeVm),
        ChangeNotifierProvider(
          create: (_) => CourseViewModel(
            SqliteCourseRepository(database),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => TaskViewModel(
            SqliteTaskRepository(database),
          ),
        ),
      ],
      child: const TugasKuliahApp(),
    ),
  );
}