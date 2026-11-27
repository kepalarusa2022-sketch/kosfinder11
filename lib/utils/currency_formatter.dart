/// Memformat bilangan bulat menjadi teks Rupiah bertitik ribuan (misal `Rp1.500.000`).
String formatRupiah(int amount) {
  final isNegative = amount < 0;
  final digits = amount.abs().toString();
  final buffer = StringBuffer();

  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }

  final prefix = isNegative ? '-Rp' : 'Rp';
  return '$prefix${buffer.toString()}';
}

/// Memformat nominal harga sewa per bulan (misal `Rp500.000/bln`).
String formatRupiahPerBulan(int amount) => '${formatRupiah(amount)}/bln';
