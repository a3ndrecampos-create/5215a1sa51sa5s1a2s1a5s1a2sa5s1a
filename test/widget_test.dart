import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:somatix/main.dart';

void main() {
  testWidgets('soma pela tela', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(const Somatix());
    for (final k in ['2', '+', '3', '=']) {
      await t.tap(find.byKey(Key('tecla$k')));
      await t.pump();
    }
    expect(t.widget<Text>(find.byKey(const Key('resultado'))).data, '5');
  });
}
