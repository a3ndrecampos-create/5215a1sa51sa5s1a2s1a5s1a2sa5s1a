import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'motor.dart';

class Calculadora extends StatefulWidget {
  const Calculadora({super.key});
  @override
  State<Calculadora> createState() => _CalculadoraState();
}

class _CalculadoraState extends State<Calculadora> {
  String conta = '', resultado = '';
  double? valor;
  bool graus = true, emFracao = false;
  List<String> historico = [];

  static const teclas = [
    ['sin(', 'cos(', 'tan(', 'ln(', 'log('],
    ['asin(', 'acos(', 'atan(', '√', '^'],
    ['(', ')', 'π', 'e', '!'],
    ['7', '8', '9', '⌫', 'AC'],
    ['4', '5', '6', '×', '÷'],
    ['1', '2', '3', '+', '−'],
    ['0', ',', '%', 'C', '='],
  ];

  static const nomes = {
    '⌫': 'apagar', 'AC': 'limpar tudo', '√': 'raiz quadrada', '^': 'elevado a',
    '!': 'fatorial', 'π': 'pi', '(': 'abre parêntese', ')': 'fecha parêntese',
    'C': 'combinação', '−': 'menos', '÷': 'dividido por', '×': 'vezes',
  };

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => historico = p.getStringList('hist') ?? []);
    });
  }

  Future<void> _salvar() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList('hist', historico);
  }

  void tocar(String t) {
    setState(() {
      if (t == 'AC') {
        conta = resultado = '';
        valor = null;
      } else if (t == '⌫') {
        final f = RegExp(r'(asin|acos|atan|sin|cos|tan|log|ln)\($')
            .firstMatch(conta);
        if (conta.isNotEmpty) {
          conta = conta.substring(0, f?.start ?? conta.length - 1);
        }
      } else if (t == '=') {
        try {
          valor = calcular(conta, graus: graus);
          resultado = formatar(valor!);
          emFracao = false;
          historico = ['$conta = $resultado', ...historico].take(50).toList();
          _salvar();
        } on FormatException catch (e) {
          valor = null;
          resultado = e.message;
        }
      } else {
        conta += t;
      }
    });
  }

  void abrirHistorico() {
    showModalBottomSheet<void>(
      context: context,
      builder: (c) => historico.isEmpty
          ? const Center(child: Text('Nenhuma conta ainda.'))
          : ListView(children: [
              TextButton(
                onPressed: () {
                  setState(() => historico = []);
                  _salvar();
                  Navigator.pop(c);
                },
                child: const Text('Limpar histórico'),
              ),
              for (final h in historico)
                ListTile(
                  title: Text(h),
                  onTap: () {
                    final r = h.split(' = ').last;
                    setState(() => conta += '($r)');
                    Navigator.pop(c);
                  },
                ),
            ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final frac = valor == null ? null : fracao(valor!);
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(children: [
        Row(children: [
          TextButton(
            onPressed: () => setState(() => graus = !graus),
            child: Text(graus ? 'GRAUS' : 'RAD'),
          ),
          const Spacer(),
          if (frac != null)
            TextButton(
              onPressed: () => setState(() {
                emFracao = !emFracao;
                resultado = emFracao ? frac : formatar(valor!);
              }),
              child: const Text('a/b ⇄ 0,0'),
            ),
          IconButton(
            tooltip: 'Histórico',
            onPressed: abrirHistorico,
            icon: const Icon(Icons.history),
          ),
        ]),
        Expanded(
          flex: 2,
          child: Align(
            alignment: Alignment.bottomRight,
            child: SingleChildScrollView(
              reverse: true,
              child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(conta.isEmpty ? '0' : conta,
                    style: tema.textTheme.titleLarge),
                if (emFracao && frac != null)
                  _Fracao(frac)
                else
                  Text(resultado,
                      key: const Key('resultado'),
                      style: tema.textTheme.headlineMedium
                          ?.copyWith(fontFamily: 'JetBrainsMono')),
              ]),
            ),
          ),
        ),
        Expanded(
          flex: 7,
          child: Column(children: [
            for (final linha in teclas)
              Expanded(
                child: Row(children: [
                  for (final t in linha)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: FilledButton.tonal(
                          key: Key('tecla$t'),
                          style: FilledButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.infinite,
                          ),
                          onPressed: () => tocar(t),
                          child: FittedBox(
                            child: Text(
                              t.length > 1 ? t.replaceAll('(', '') : t,
                              semanticsLabel: nomes[t],
                            ),
                          ),
                        ),
                      ),
                    ),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}

class _Fracao extends StatelessWidget {
  const _Fracao(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) {
    final partes = texto.split('/');
    final estilo = Theme.of(context)
        .textTheme
        .headlineSmall
        ?.copyWith(fontFamily: 'JetBrainsMono');
    return Semantics(
      label: '${partes[0]} sobre ${partes[1]}',
      excludeSemantics: true,
      child: IntrinsicWidth(
        child: Column(children: [
          Text(partes[0], style: estilo),
          const Divider(height: 4, thickness: 2),
          Text(partes[1], style: estilo),
        ]),
      ),
    );
  }
}
