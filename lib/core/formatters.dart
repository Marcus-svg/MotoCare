String moneyBr(num n) {
  final fixed = n.toStringAsFixed(2).split('.');
  final original = fixed[0];
  final negative = original.startsWith('-');
  final digits = negative ? original.substring(1) : original;
  final buffer = StringBuffer();
  for (var i=0;i<digits.length;i++) {
    if (i>0 && (digits.length-i)%3==0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return 'R\$ ${negative?'-':''}$buffer,${fixed[1]}';
}
String kmBr(int km) => km.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m)=>'.');
String dateBr(DateTime d) => '${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}';
