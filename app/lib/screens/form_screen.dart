import 'package:flutter/material.dart';

import '../models/estudiante.dart';
import '../services/api_service.dart';

class FormScreen extends StatefulWidget {
  final ApiService api;
  final Estudiante? estudiante;

  const FormScreen({super.key, required this.api, this.estudiante});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _form = GlobalKey<FormState>();
  late final _control = TextEditingController(text: widget.estudiante?.numeroControl);
  late final _nombre = TextEditingController(text: widget.estudiante?.nombre);
  late final _apellidos = TextEditingController(text: widget.estudiante?.apellidos);
  late final _carrera = TextEditingController(text: widget.estudiante?.carrera);
  late final _semestre = TextEditingController(text: widget.estudiante?.semestre.toString());
  late final _email = TextEditingController(text: widget.estudiante?.email);
  bool _guardando = false;
  Map<String, String> _erroresServidor = {};

  bool get _editando => widget.estudiante != null;

  @override
  void dispose() {
    for (final c in [_control, _nombre, _apellidos, _carrera, _semestre, _email]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _obligatorio(String? v) => (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null;

  Future<void> _guardar() async {
    setState(() => _erroresServidor = {});
    if (!_form.currentState!.validate()) return;
    setState(() => _guardando = true);

    final estudiante = Estudiante(
      numeroControl: _control.text.trim().toUpperCase(),
      nombre: _nombre.text.trim(),
      apellidos: _apellidos.text.trim(),
      carrera: _carrera.text.trim(),
      semestre: int.parse(_semestre.text.trim()),
      email: _email.text.trim(),
    );

    try {
      if (_editando) {
        await widget.api.actualizar(estudiante);
      } else {
        await widget.api.crear(estudiante);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _erroresServidor = e.campos);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.mensaje)));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Widget _campo(
    String etiqueta,
    TextEditingController c,
    String clave, {
    String? Function(String?)? validador,
    TextInputType? teclado,
    bool habilitado = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: c,
        enabled: habilitado,
        keyboardType: teclado,
        validator: validador,
        decoration: InputDecoration(
          labelText: etiqueta,
          border: const OutlineInputBorder(),
          errorText: _erroresServidor[clave],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar estudiante' : 'Nuevo estudiante')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _campo('Número de control', _control, 'numero_control',
                    habilitado: !_editando,
                    validador: (v) {
                      final t = v?.trim() ?? '';
                      if (t.isEmpty) return 'Campo obligatorio';
                      if (!RegExp(r'^[A-Za-z0-9]{8,10}$').hasMatch(t)) {
                        return 'Debe tener de 8 a 10 letras o números';
                      }
                      return null;
                    }),
                _campo('Nombre(s)', _nombre, 'nombre', validador: _obligatorio),
                _campo('Apellidos', _apellidos, 'apellidos', validador: _obligatorio),
                _campo('Carrera', _carrera, 'carrera', validador: _obligatorio),
                _campo('Semestre', _semestre, 'semestre',
                    teclado: TextInputType.number,
                    validador: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      return (n == null || n < 1 || n > 14) ? 'Número entre 1 y 14' : null;
                    }),
                _campo('Correo (opcional)', _email, 'email',
                    teclado: TextInputType.emailAddress,
                    validador: (v) {
                      final t = v?.trim() ?? '';
                      if (t.isEmpty) return null;
                      return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t) ? null : 'Correo no válido';
                    }),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _guardando ? null : _guardar,
                  icon: _guardando
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.save),
                  label: Text(_editando ? 'Guardar cambios' : 'Registrar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
