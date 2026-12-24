import 'package:flutter_test/flutter_test.dart';
import 'package:somatix/motor.dart';

void main() {
  test('precedência e funções', () {
    expect(calcular('2+3×4'), 14);
    expect(calcular('−2^2'), -4);
    expect(calcular('2^3^2'), 512);
    expect(calcular('sin(30)'), closeTo(0.5, 1e-12));
    expect(calcular('5C2'), 10);
    expect(calcular('√(16)+3!'), 10);
    expect(calcular('0,1+0,2'), closeTo(0.3, 1e-12));
  });

  test('erros', () {
    for (final e in ['1÷0', 'tan(90)', '2+', 'sqrt(−1)', '3,5!']) {
      expect(() => calcular(e), throwsFormatException, reason: e);
    }
  });

  test('formato, fração e equação', () {
    expect(formatar(0.5), '0,5');
    expect(formatar(100), '100');
    expect(fracao(0.75), '3/4');
    expect(resolver(1, -5, 6), contains('x₁ = 3'));
  });
}
