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

  bool segunda = false;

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
                    setState(() {
                      conta += '($r)';
                      resultado = '';
                      valor = null;
                      emFracao = false;
                    });
                    Navigator.pop(c);
                  },
                ),
            ]),
    );
  }

  String get previa {
    if (resultado.isNotEmpty) return resultado;
    if (conta.isEmpty) return '0';
    try {
      return formatar(calcular(conta, graus: graus));
    } on FormatException catch (_) {
      return '';
    }
  }

  Widget _tecla(String t, Color fundo, Color texto,
      {String? rotulo, int flex = 1, double tamanho = 26, VoidCallback? acao}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Material(
          color: fundo,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('tecla$t'),
            onTap: acao ?? () => _digitar(t),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  rotulo ?? t,
                  semanticsLabel: nomes[t],
                  style: TextStyle(
                      color: texto,
                      fontSize: tamanho,
                      fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Limpa o resultado anterior antes de continuar digitando.
  void _digitar(String t) {
    if (t != '=' && resultado.isNotEmpty) {
      setState(() => resultado = '');
      valor = null;
      emFracao = false;
    }
    tocar(t);
  }

  Widget _linha(List<Widget> teclas) => Expanded(
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch, children: teclas),
      );

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final claro = cores.brightness == Brightness.light;
    final frac = valor == null ? null : fracao(valor!);
    final numero = claro ? Colors.white : const Color(0xFF222838);
    final cientifica = claro ? const Color(0xFFE9EBF5) : const Color(0xFF181D29);
    final operador = claro ? const Color(0xFFDDE1FF) : const Color(0xFF303A73);
    final alerta = claro ? const Color(0xFFFFE4C2) : const Color(0xFF4A3414);
    final textoAlerta = claro ? const Color(0xFF8A4800) : const Color(0xFFFFB95C);

    Widget n(String t) => _tecla(t, numero, cores.onSurface);
    Widget op(String t) => _tecla(t, operador, cores.onSurface, tamanho: 30);
    Widget f(String t, [String? rotulo]) => _tecla(
        t, cientifica, cores.onSurface,
        rotulo: rotulo, tamanho: 17);
    Widget trig(String nome) => segunda
        ? f('a$nome(', '$nome⁻¹')
        : f('$nome(', nome);

    return Padding(
      padding: const EdgeInsets.fromLTRB(9, 0, 9, 6),
      child: Column(children: [
        Expanded(
          flex: 4,
          child: Container(
            margin: const EdgeInsets.all(3),
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 10),
            decoration: BoxDecoration(
              color: cientifica,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(children: [
              Row(children: [
                ActionChip(
                  label: Text(graus ? 'GRAUS' : 'RAD'),
                  onPressed: () => setState(() {
                    graus = !graus;
                    resultado = '';
                    valor = null;
                  }),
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
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomRight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(conta,
                            style: TextStyle(
                                fontSize: 22, color: cores.onSurfaceVariant)),
                        if (emFracao && frac != null)
                          _Fracao(frac)
                        else
                          Text(previa,
                              key: const Key('resultado'),
                              style: const TextStyle(
                                  fontFamily: 'JetBrainsMono', fontSize: 48)),
                      ],
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
        Expanded(
          flex: 3,
          child: Column(children: [
            _linha([
              _tecla('2nd', segunda ? cores.primary : alerta,
                  segunda ? cores.onPrimary : textoAlerta,
                  tamanho: 17,
                  acao: () => setState(() => segunda = !segunda)),
              trig('sin'), trig('cos'), trig('tan'), f('√'),
            ]),
            _linha([f('ln(', 'ln'), f('log(', 'log'), f('^', 'xʸ'), f('π'), f('e')]),
            _linha([f('('), f(')'), f('!', 'n!'), f('C', 'nCr'), f('P', 'nPr')]),
          ]),
        ),
        Expanded(
          flex: 6,
          child: Column(children: [
            _linha([
              _tecla('AC', alerta, textoAlerta),
              _tecla('⌫', alerta, textoAlerta),
              op('%'),
              op('÷'),
            ]),
            _linha([n('7'), n('8'), n('9'), op('×')]),
            _linha([n('4'), n('5'), n('6'), op('−')]),
            _linha([n('1'), n('2'), n('3'), op('+')]),
            _linha([
              n('0'),
              n(','),
              _tecla('=', cores.primary, cores.onPrimary, flex: 2, tamanho: 32),
            ]),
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
