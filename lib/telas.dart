import 'package:flutter/material.dart';
import 'motor.dart';

double? _numero(String t) => double.tryParse(t.trim().replaceAll(',', '.'));

Widget _campo(String rotulo, ValueChanged<String> aoMudar, [String? inicial]) =>
    TextFormField(
      initialValue: inicial,
      onChanged: aoMudar,
      decoration: InputDecoration(labelText: rotulo),
    );

class Grafico extends StatefulWidget {
  const Grafico({super.key});
  @override
  State<Grafico> createState() => _GraficoState();
}

class _GraficoState extends State<Grafico> {
  String f = 'x^2-4';
  double alcance = 10;

  @override
  Widget build(BuildContext context) {
    String? erro;
    try {
      // valida a escrita; um ponto fora do domínio não é erro
      calcular(f, graus: false, x: 0.5);
    } on FormatException catch (_) {
      erro = 'Confira a função (ex.: x^2-4, sin(x))';
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        _campo('y =', (t) => setState(() => f = t), f),
        if (erro != null) Text(erro),
        Expanded(
          child: ClipRect(
            child: CustomPaint(
              size: Size.infinite,
              painter: _Curva(f, alcance, Theme.of(context).colorScheme),
            ),
          ),
        ),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(
            tooltip: 'Aproximar',
            onPressed: () => setState(() => alcance /= 2),
            icon: const Icon(Icons.zoom_in),
          ),
          Text('x e y de −${formatar(alcance)} a ${formatar(alcance)} (rad)'),
          IconButton(
            tooltip: 'Afastar',
            onPressed: () => setState(() => alcance *= 2),
            icon: const Icon(Icons.zoom_out),
          ),
        ]),
      ]),
    );
  }
}

class _Curva extends CustomPainter {
  _Curva(this.f, this.r, this.cores);
  final String f;
  final double r;
  final ColorScheme cores;

  @override
  void paint(Canvas canvas, Size s) {
    final eixo = Paint()..color = cores.outline;
    canvas.drawLine(Offset(0, s.height / 2), Offset(s.width, s.height / 2), eixo);
    canvas.drawLine(Offset(s.width / 2, 0), Offset(s.width / 2, s.height), eixo);
    final traco = Paint()
      ..color = cores.primary
      ..strokeWidth = 3;
    Offset? antes;
    for (var px = 0.0; px <= s.width; px++) {
      Offset? agora;
      try {
        final y = calcular(f, graus: false, x: (px / s.width * 2 - 1) * r);
        agora = Offset(px, s.height / 2 * (1 - y / r));
      } on FormatException catch (_) {
        agora = null;
      }
      if (antes != null &&
          agora != null &&
          (agora.dy - antes.dy).abs() < s.height) {
        canvas.drawLine(antes, agora, traco);
      }
      antes = agora;
    }
  }

  @override
  bool shouldRepaint(_Curva o) => o.f != f || o.r != r || o.cores != cores;
}

class Equacoes extends StatefulWidget {
  const Equacoes({super.key});
  @override
  State<Equacoes> createState() => _EquacoesState();
}

class _EquacoesState extends State<Equacoes> {
  String a = '', b = '', c = '';
  List<String> passos = [];

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('ax² + bx + c = 0 (use a = 0 para 1º grau)'),
          _campo('a', (t) => a = t),
          _campo('b', (t) => b = t),
          _campo('c', (t) => c = t),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => setState(() {
              final va = _numero(a), vb = _numero(b), vc = _numero(c);
              passos = va == null || vb == null || vc == null
                  ? ['Preencha a, b e c com números.']
                  : resolver(va, vb, vc);
            }),
            child: const Text('Resolver'),
          ),
          for (final p in passos) ListTile(title: Text(p)),
        ],
      );
}

class Conversor extends StatefulWidget {
  const Conversor({super.key});
  @override
  State<Conversor> createState() => _ConversorState();
}

class _ConversorState extends State<Conversor> {
  // fator em relação à unidade base de cada grupo
  static const grupos = <String, Map<String, double>>{
    'Comprimento': {'m': 1, 'km': 1000, 'cm': 0.01, 'mm': 0.001, 'mi': 1609.344, 'pol': 0.0254},
    'Massa': {'kg': 1, 'g': 0.001, 't': 1000, 'lb': 0.45359237},
    'Tempo': {'s': 1, 'min': 60, 'h': 3600, 'dia': 86400},
    'Volume': {'L': 1, 'mL': 0.001, 'm³': 1000},
  };
  String grupo = 'Comprimento', de = 'm', para = 'km', entrada = '';

  Widget _lista(String atual, Iterable<String> itens, ValueChanged<String> mudar) =>
      DropdownButton<String>(
        value: atual,
        isExpanded: true,
        items: [for (final i in itens) DropdownMenuItem(value: i, child: Text(i))],
        onChanged: (v) => setState(() => mudar(v!)),
      );

  @override
  Widget build(BuildContext context) {
    final u = grupos[grupo]!;
    final v = _numero(entrada);
    return ListView(padding: const EdgeInsets.all(16), children: [
      _lista(grupo, grupos.keys, (g) {
        grupo = g;
        de = grupos[g]!.keys.first;
        para = grupos[g]!.keys.elementAt(1);
      }),
      _campo('Valor', (t) => setState(() => entrada = t)),
      _lista(de, u.keys, (x) => de = x),
      const Center(child: Icon(Icons.arrow_downward)),
      _lista(para, u.keys, (x) => para = x),
      if (v != null)
        Text('${formatar(v * u[de]! / u[para]!)} $para',
            style: Theme.of(context).textTheme.headlineMedium),
    ]);
  }
}
