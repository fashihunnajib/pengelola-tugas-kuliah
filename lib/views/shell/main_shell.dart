import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pengelola_tugas_kuliah/viewmodels/theme_viewmodel.dart';
// Saat Fase 2 (semua PR di-merge), aktifkan 3 import di bawah:
// import 'package:pengelola_tugas_kuliah/views/dashboard/dashboard_screen.dart';
// import 'package:pengelola_tugas_kuliah/views/tasks/task_list_screen.dart';
// import 'package:pengelola_tugas_kuliah/views/courses/course_list_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _goToTab(int tabIndex) {
    setState(() => _index = tabIndex);
  }

  @override
  Widget build(BuildContext context) {
    final themeVm = context.watch<ThemeViewModel>();
    const titles = ['Ringkasan', 'Daftar Tugas', 'Mata Kuliah'];

    // Saat Fase 2, ganti 3 Center(...) di bawah dengan:
    // DashboardScreen(onOpenTasksTab: () => _goToTab(1)),
    // const TaskListScreen(),
    // const CourseListScreen(),
    final pages = [
      const Center(child: Text("Tab Ringkasan (Peran 5 - Fa'izal)")),
      const Center(child: Text('Tab Daftar Tugas (Peran 4 - Keysya)')),
      const Center(child: Text('Tab Mata Kuliah (Peran 3 - Sandy)')),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_index]),
        actions: [
          IconButton(
            tooltip: themeVm.isDark ? 'Mode Terang' : 'Mode Gelap',
            icon: Icon(themeVm.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: themeVm.toggleTheme,
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goToTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Ringkasan',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Tugas',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Matkul',
          ),
        ],
      ),
    );
  }
}
