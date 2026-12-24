import 'dart:math' as m;

/// Interpreta e calcula uma expressão. Lança FormatException se inválida.
double calcular(String texto, {bool graus = true, double x = 0}) {
  final p = _Parser(
      texto.replaceAll(' ', '').replaceAll(',', '.').replaceAll('×', '*')
          .replaceAll('÷', '/').replaceAll('−', '-'),
      graus, x);
  final v = p.soma();
  if (p.i < p.s.length || v.isNaN || v.isInfinite) {
    throw const FormatException('Expressão inválida');
  }
  return v;
}

class _Parser {
  _Parser(this.s, this.graus, this.x);
  final String s;
  final bool graus;
  final double x;
  int i = 0;

  bool pega(String t) {
    if (!s.startsWith(t, i)) return false;
    i += t.length;
    return true;
  }

  double soma() {
    var v = termo();
    while (true) {
      if (pega('+')) {
        v += termo();
      } else if (pega('-')) {
        v -= termo();
      } else {
        return v;
      }
    }
  }

  double termo() {
    var v = unario();
    while (true) {
      if (pega('*')) {
        v *= unario();
      } else if (pega('/')) {
        v /= unario();
      } else if (pega('C')) {
        v = _comb(v, unario(), true);
      } else if (pega('P')) {
        v = _comb(v, unario(), false);
      } else if (i < s.length && RegExp(r'[(a-zπ√]').hasMatch(s[i])) {
        v *= unario(); // multiplicação implícita: 2π, 3(4)
      } else {
        return v;
      }
    }
  }

  double unario() {
    if (pega('-')) return -unario();
    if (pega('+')) return unario();
    final base = posfixo();
    return pega('^') ? m.pow(base, unario()).toDouble() : base;
  }

  double posfixo() {
    var v = atomo();
    while (true) {
      if (pega('!')) {
        v = _fatorial(v);
      } else if (pega('%')) {
        v /= 100;
      } else {
        return v;
      }
    }
  }

  double atomo() {
    if (pega('(')) return fecha();
    if (pega('√')) return m.sqrt(posfixo());
    final rad = graus ? m.pi / 180 : 1.0;
    double limpa(double v) => v.abs() < 1e-12 ? 0 : v;
    final funcoes = <String, double Function(double)>{
      'asin': (a) => m.asin(a) / rad,
      'acos': (a) => m.acos(a) / rad,
      'atan': (a) => m.atan(a) / rad,
      'sin': (a) => limpa(m.sin(a * rad)),
      'cos': (a) => limpa(m.cos(a * rad)),
      'tan': (a) => limpa(m.cos(a * rad)) == 0
          ? double.nan
          : limpa(m.tan(a * rad)),
      'sqrt': m.sqrt,
      'ln': m.log,
      'log': (a) => m.log(a) / m.ln10,
    };
    for (final f in funcoes.entries) {
      if (pega('${f.key}(')) return f.value(fecha());
    }
    if (pega('π') || pega('pi')) return m.pi;
    if (pega('e')) return m.e;
    if (pega('x')) return x;
    final n = RegExp(r'\d+(\.\d*)?|\.\d+').matchAsPrefix(s, i);
    if (n == null) throw const FormatException('Expressão inválida');
    i = n.end;
    return double.parse(n[0]!);
  }

  double fecha() {
    final v = soma();
    // parêntese final pode ficar aberto
    if (!pega(')') && i < s.length) {
      throw const FormatException('Falta )');
    }
    return v;
  }
}

double _fatorial(double n) {
  if (n < 0 || n > 170 || n != n.roundToDouble()) {
    throw const FormatException('Fatorial inválido');
  }
  var r = 1.0;
  for (var k = 2; k <= n; k++) {
    r *= k;
  }
  return r;
}

double _comb(double n, double k, bool combinacao) {
  if (k > n || k < 0) throw const FormatException('Valores inválidos');
  final r = _fatorial(n) / _fatorial(n - k);
  return (combinacao ? r / _fatorial(k) : r).roundToDouble();
}

String formatar(double v) {
  if (v == 0) return '0';
  var t = v.toStringAsPrecision(12);
  final partes = t.split('e');
  var base = partes[0];
  if (base.contains('.')) {
    base = base.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }
  if (partes.length > 1) base = '$base×10^${partes[1].replaceAll('+', '')}';
  return base.replaceAll('.', ',');
}

/// Fração aproximada (denominador até 10000), ou null.
String? fracao(double v) {
  if (v.abs() > 1e9) return null;
  for (var d = 2; d <= 10000; d++) {
    final n = (v * d).round();
    if ((v - n / d).abs() < 1e-10) {
      return (v - v.round()).abs() < 1e-10 ? null : '$n/$d';
    }
  }
  return null;
}

/// Passo a passo de ax² + bx + c = 0.
List<String> resolver(double a, double b, double c) {
  String f(double v) => formatar(v);
  if (a == 0) {
    if (b == 0) return ['a e b são zero: não há o que resolver.'];
    return [
      'Equação de 1º grau: bx + c = 0',
      'Passe c para o outro lado: ${f(b)}x = ${f(-c)}',
      'Divida por b: x = ${f(-c / b)}',
    ];
  }
  final d = b * b - 4 * a * c;
  final passos = [
    'Equação de 2º grau: a = ${f(a)}, b = ${f(b)}, c = ${f(c)}',
    'Δ = b² − 4ac = ${f(d)}',
  ];
  if (d < 0) {
    final re = -b / (2 * a), im = m.sqrt(-d) / (2 * a).abs();
    return [...passos, 'Δ < 0: não há raízes reais.',
      'Raízes complexas: ${f(re)} ± ${f(im)}i'];
  }
  return [
    ...passos,
    'x = (−b ± √Δ) / 2a',
    'x₁ = ${f((-b + m.sqrt(d)) / (2 * a))}',
    'x₂ = ${f((-b - m.sqrt(d)) / (2 * a))}',
  ];
}
