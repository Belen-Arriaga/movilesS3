import 'dart:async';

import 'package:flutter/foundation.dart'; // ★
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

// ★ ViewModel
class ContadorViewModel extends ChangeNotifier {
  int _valor = 0;
  String _historial = '';

  int get valor => _valor;
  String get historial => _historial;

  void incrementar() {
    _valor++;
    _historial += 'Incrementado a $_valor\n';
    notifyListeners();
  }

  void resetear() {
    _valor = 0;
    _historial = 'Reseteado.\n';
    notifyListeners();
  }
}

final contadorVM = ContadorViewModel(); // ★

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int _contador = 0;
  String _mensaje = 'Presiona el botón';
  int _segundos = 0;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    print('Widget creado.');
    _timer = Timer.periodic(
      const Duration(seconds: 1),
          (_) => setState(() => _segundos++),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    print('Widget eliminado.');
    super.dispose();
  }

  Future<void> _irASegundaPantalla(BuildContext context) async {
    final resultado = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => SegundaPantalla(valorRecibido: _contador),
      ),
    );
    if (!mounted) return;
    setState(() {
      _mensaje = resultado != null
          ? 'Recibido: "$resultado"'
          : 'El usuario canceló sin enviar';
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text('Tiempo: $_segundos')),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$_contador',
                  style: const TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(_mensaje),
                const SizedBox(height: 24),
                // ★ ListenableBuilder para el ViewModel
                ListenableBuilder(
                  listenable: contadorVM,
                  builder: (context, _) => Text(
                    'ViewModel: ${contadorVM.valor}',
                    style: const TextStyle(fontSize: 48),
                  ),
                ),
                Text(contadorVM.historial),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _contador++;
                      _mensaje = _contador == 1
                          ? 'Mi primer Toque'
                          : 'Has tocado $_contador veces';
                    });
                  },
                  child: const Text('Toccar'),
                ),
                ElevatedButton(
                  onPressed: () => _irASegundaPantalla(context),
                  child: const Text('Ir a Segunda Pantalla'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SegundaPantalla extends StatefulWidget {
  final int valorRecibido;

  const SegundaPantalla({super.key, required this.valorRecibido});

  @override
  State<SegundaPantalla> createState() => _SegundaPantallaState();
}

class _SegundaPantallaState extends State<SegundaPantalla> {
  final _formKey = GlobalKey<FormState>();
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _enviar() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop<String>(context, _ctrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Valor: ${widget.valorRecibido}')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _ctrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Escribe algo (min. 5 chars)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Campo requerido';
                  if (v.trim().length < 5) return 'Mínimo 5 caracteres';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _enviar,
                child: const Text('Enviar'),
              ),
              const SizedBox(height: 16),
              // ★ Botones del ViewModel
              ElevatedButton(
                onPressed: () => contadorVM.incrementar(),
                child: const Text('Incrementar desde P2'),
              ),
              ElevatedButton(
                onPressed: () => contadorVM.resetear(),
                child: const Text('Resetear'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}