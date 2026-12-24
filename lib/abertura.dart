import 'dart:async';
import 'package:flutter/material.dart';

const corAbertura = Color(0xFF101433);

class Abertura extends StatefulWidget {
  const Abertura({super.key, required this.destino});
  final Widget destino;
  @override
  State<Abertura> createState() => _AberturaState();
}

class _AberturaState extends State<Abertura> {
  Timer? espera;
  bool pronto = false;

  @override
  void initState() {
    super.initState();
    espera = Timer(const Duration(milliseconds: 1600), () {
      setState(() => pronto = true);
    });
  }

  @override
  void dispose() {
    espera?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: pronto ? widget.destino : const _Marca(),
      );
}

class _Marca extends StatelessWidget {
  const _Marca();

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: corAbertura,
        body: SafeArea(
          child: Center(
            child: Column(children: [
              const Spacer(flex: 3),
              Image.asset('assets/icone.png', width: 112, height: 112),
              const SizedBox(height: 24),
              const Text('Somatix',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              const Text('Calculadora científica',
                  style: TextStyle(color: Color(0xFFAAB4FF), fontSize: 15)),
              const Spacer(flex: 4),
              const Text('From',
                  style: TextStyle(color: Color(0xFF8A90B8), fontSize: 13)),
              const SizedBox(height: 4),
              const Text('Andre Campos',
                  style: TextStyle(
                      color: Color(0xFFFFB95C),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1)),
              const SizedBox(height: 32),
            ]),
          ),
        ),
      );
}
