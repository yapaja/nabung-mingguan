import 'package:intl/intl.dart';

final _rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

String formatRupiah(num value) => _rupiah.format(value);

String formatTanggal(DateTime d) =>
    DateFormat('d MMM yyyy', 'id_ID').format(d);

final _compact = NumberFormat.compact(locale: 'id_ID');

String formatCompact(num value) => _compact.format(value);

const namaHari = [
  '',
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];
