// FILE: lib/utils/formatters.dart
import 'package:intl/intl.dart';

String formatRupiah(int amount) {
  final format = NumberFormat('#,##0', 'id_ID');
  final formatted = format.format(amount.abs()).replaceAll(',', '.');
  return '${amount < 0 ? '-' : ''}Rp$formatted';
}

String formatRupiahSingkat(int amount) {
  final absAmount = amount.abs();
  final sign = amount < 0 ? '-' : '';
  if (absAmount >= 1000000) {
    final jt = absAmount / 1000000;
    final hasFraction = jt != jt.roundToDouble();
    final formatted = jt.toStringAsFixed(hasFraction ? 1 : 0).replaceAll('.', ',');
    return 'Rp$sign$formatted jt';
  } else if (absAmount >= 1000) {
    final rb = (absAmount / 1000).round();
    return 'Rp$sign$rb rb';
  } else {
    return 'Rp$sign$absAmount';
  }
}

int parseRupiah(String input) {
  String cleanInput = input.replaceAll(RegExp(r'[^0-9]'), '');
  if (cleanInput.isEmpty) return 0;
  return int.tryParse(cleanInput) ?? 0;
}

const List<String> _namaBulanPanjang = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
];

const List<String> _namaBulanSingkat = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
];

String namaBulan(int month) {
  if (month < 1 || month > 12) return '';
  return _namaBulanPanjang[month - 1];
}

String _namaBulanShort(int month) {
  if (month < 1 || month > 12) return '';
  return _namaBulanSingkat[month - 1];
}

String formatTanggal(DateTime date) {
  return '${date.day} ${_namaBulanShort(date.month)} ${date.year}';
}

String formatTanggalPanjang(DateTime date) {
  return '${date.day} ${namaBulan(date.month)} ${date.year}';
}

String labelHariRelatif(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final target = DateTime(date.year, date.month, date.day);

  if (target.isAtSameMomentAs(today)) {
    return 'Hari ini';
  } else if (target.isAtSameMomentAs(yesterday)) {
    return 'Kemarin';
  } else {
    return formatTanggal(date);
  }
}
