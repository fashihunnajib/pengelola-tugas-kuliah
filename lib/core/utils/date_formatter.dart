import 'package:intl/intl.dart';

class DateFormatter {
  static final _fullFormat = DateFormat('dd/MM/yyyy HH:mm');
  static final _dateOnly = DateFormat('dd/MM/yyyy');

  static String formatDateTime(DateTime dt) => _fullFormat.format(dt);
  static String formatDate(DateTime dt) => _dateOnly.format(dt);

  static String relativeDeadline(DateTime deadline, [DateTime? now]) {
    final current = now ?? DateTime.now();
    final diff = deadline.difference(current);

    if (diff.isNegative) {
      final past = diff.abs();
      if (past.inDays >= 1) return 'Terlambat ${past.inDays} hari';
      if (past.inHours >= 1) return 'Terlambat ${past.inHours} jam';
      return 'Terlambat ${past.inMinutes} menit';
    }
    if (diff.inDays >= 1) return 'Sisa ${diff.inDays} hari';
    if (diff.inHours >= 1) return 'Sisa ${diff.inHours} jam';
    return 'Segera berakhir';
  }
}
