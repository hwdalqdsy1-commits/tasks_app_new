import 'dart:io';
void main() {
  var s = File('main.dart').readAsStringSync();
  s = s.replaceAll('(widget.ar ?', '(ar ?');
    s = s.replaceAll('const [', '[').replaceAll('const {', '{');
  s = s.replaceAll(RegExp(r'const (?=[A-Z])'), '');
    s = s.replaceAll(RegExp(r'const (?=<)'), '');
      s = s.replaceAll('(ar ?', '(gAr ?');
  if (!s.contains('bool gAr')) {
    s = s.replaceFirstMapped(RegExp(r"(import [^;]+;\n)"),
        (m) => '${m[1]}bool gAr = true;\n');
  }
  s = s.replaceAllMapped(RegExp(r'ar\s*=\s*!ar'),
      (m) => 'ar = !ar; gAr = ar');
  s = s.replaceAll('static const ', 'static final ');
  s = s.replaceAllMapped(RegExp(r'^(\s*)const (\w+( \w+)? =)', multiLine: true), (m) => '${m[1]}final ${m[2]}');
  var re = RegExp(r'class (\w+) extends State<(\w+)>\s*\{');
  var out = StringBuffer();
  var last = 0;
  for (var m in re.allMatches(s)) {
    out.write(s.substring(last, m.end));
    var rest = s.substring(m.end);
    var next = rest.indexOf('\nclass ');
    var body = next < 0 ? rest : rest.substring(0, next);
    if (!body.contains('bool ar') && !body.contains('get ar')) {
      out.write('\n  bool get ar => widget.ar;');
    }
    last = m.end;
  }
  out.write(s.substring(last));
  File('main.dart').writeAsStringSync(out.toString());
  print('fixed');
}