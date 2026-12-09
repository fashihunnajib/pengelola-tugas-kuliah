# Pengelola Tugas Kuliah (Flutter Offline — Pilihan B)

Aplikasi Flutter 100% offline untuk membantu mahasiswa mengelola mata kuliah,
memantau tenggat tugas, menyaring tugas per mata kuliah/status, dan menandai
tugas yang melewati tenggat serta belum selesai.

## Cara Menjalankan Proyek & Pengujian
```bash
flutter pub get
flutter run
flutter test
```

## Arsitektur (MVVM Berlapis)
- `lib/views/` — Menampilkan state & meneruskan aksi pengguna.
- `lib/viewmodels/` — State management (`Provider` + `ChangeNotifier`)
  dengan 4 state (`loading`, `empty`, `success`, `error`).
- `lib/data/repositories/` — Query filter & penjagaan integritas relasi.
- `lib/data/database/` — `DatabaseHelper` (`sqflite`, `foreign_keys = ON`).

### Diagram Alur Data (Simpan Tugas -> Daftar & Ringkasan Terbarui)
```mermaid
flowchart LR
  V["View (TaskFormScreen)"] -->|"1. saveTask()"| VM["TaskViewModel"]
  VM -->|"2. insert()"| R["SqliteTaskRepository"]
  R -->|"3. INSERT SQL"| DB[("SQLite lokal")]
  DB -->|"4. Query ulang"| R
  R -->|"5. List terbaru"| VM
  VM -->|"6. notifyListeners()"| UI["TaskList & Dashboard"]
```

## Skema Tabel SQLite & Relasi
```mermaid
erDiagram
  COURSES ||--o{ TASKS : "ON DELETE RESTRICT"
  COURSES {
    INTEGER id PK
    TEXT code UK "UNIQUE"
    TEXT name
    TEXT lecturer
    INTEGER color_value
  }
  TASKS {
    INTEGER id PK
    INTEGER course_id FK
    TEXT title
    TEXT description
    TEXT deadline
    TEXT status
  }
```

## Hasil Uji Manual
| No | Skenario Uji | Kondisi | Hasil |
| :-: | :--- | :--- | :-: |
| 1 | CRUD Mata Kuliah | Mode Pesawat | Lulus |
| 2 | CRUD Tugas & update ringkasan | Mode Pesawat | Lulus |
| 3 | Hapus Matkul masih punya tugas (ditolak) | Mode Pesawat | Lulus |
| 4 | Tugas lewat tenggat & belum selesai | Mode Pesawat | Lulus |
| 5 | Force close & buka ulang (persistensi) | Mode Pesawat | Lulus |