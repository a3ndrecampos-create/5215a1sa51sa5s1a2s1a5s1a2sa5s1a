import 'package:flutter/material.dart';
import 'abertura.dart';
import 'calculadora.dart';
import 'premium.dart';
import 'telas.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Somatix(comAbertura: true));
  iniciarServicos();
}

class Somatix extends StatelessWidget {
  const Somatix({super.key, this.comAbertura = false});
  final bool comAbertura;

  ThemeData _tema(Brightness b) {
    final claro = b == Brightness.light;
    return ThemeData(
      fontFamily: 'Inter',
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF3B4CCA),
        brightness: b,
      ).copyWith(
        primary: Color(claro ? 0xFF3B4CCA : 0xFFAAB4FF),
        surface: Color(claro ? 0xFFF7F8FC : 0xFF10131A),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Somatix',
        debugShowCheckedModeBanner: false,
        theme: _tema(Brightness.light),
        darkTheme: _tema(Brightness.dark),
        home: comAbertura
            ? const Abertura(destino: Inicio())
            : const Inicio(),
      );
}

class Inicio extends StatefulWidget {
  const Inicio({super.key});
  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  int aba = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Somatix'), actions: [
          IconButton(
            tooltip: 'Premium',
            onPressed: () => abrirPremium(context),
            icon: const Icon(Icons.workspace_premium),
          ),
        ]),
        body: SafeArea(
          child: Column(children: [
            Expanded(child: IndexedStack(index: aba, children: const [
            Calculadora(),
            Grafico(),
            Equacoes(),
            Conversor(),
          ])),
          ]),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: aba,
          onDestinationSelected: (i) => setState(() => aba = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.calculate), label: 'Calcular'),
            NavigationDestination(icon: Icon(Icons.show_chart), label: 'Gráfico'),
            NavigationDestination(icon: Icon(Icons.functions), label: 'Equações'),
            NavigationDestination(icon: Icon(Icons.swap_horiz), label: 'Converter'),
          ],
        ),
      );
}
