import 'dart:async';

import 'package:flutter/material.dart';

import '../models/estudiante.dart';
import '../services/api_service.dart';
import 'form_screen.dart';

class ListaScreen extends StatefulWidget {
  final ApiService? api;

  const ListaScreen({super.key, this.api});

  @override
  State<ListaScreen> createState() => _ListaScreenState();
}

class _ListaScreenState extends State<ListaScreen> {
  late final ApiService _api = widget.api ?? ApiService();
  final _busqueda = TextEditingController();
  Timer? _espera;
  List<Estudiante> _estudiantes = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _espera?.cancel();
    _busqueda.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final lista = await _api.listar(busqueda: _busqueda.text.trim());
      if (!mounted) return;
      setState(() => _estudiantes = lista);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.mensaje);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _alEscribir(String _) {
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 350), _cargar);
  }

  Future<void> _abrirFormulario([Estudiante? estudiante]) async {
    final guardado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => FormScreen(api: _api, estudiante: estudiante)),
    );
    if (guardado == true) _cargar();
  }

  Future<void> _eliminar(Estudiante e) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar estudiante'),
        content: Text('¿Eliminar a ${e.nombreCompleto} (${e.numeroControl})?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade400),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    try {
      await _api.eliminar(e.numeroControl);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${e.nombreCompleto} eliminado')));
      _cargar();
    } on ApiException catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err.mensaje)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Estudiantes')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  controller: _busqueda,
                  onChanged: _alEscribir,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Buscar por número de control o nombre',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              Expanded(child: _contenido()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _contenido() {
    if (_cargando) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 8),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: _cargar, child: const Text('Reintentar')),
          ],
        ),
      );
    }
    if (_estudiantes.isEmpty) {
      return const Center(child: Text('No hay estudiantes registrados'));
    }
    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: _estudiantes.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final e = _estudiantes[i];
          return ListTile(
            leading: CircleAvatar(child: Text(e.nombre.isEmpty ? '?' : e.nombre[0].toUpperCase())),
            title: Text(e.nombreCompleto),
            subtitle: Text('${e.numeroControl} · ${e.carrera} · ${e.semestre}° sem.'),
            onTap: () => _abrirFormulario(e),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Editar',
                  icon: const Icon(Icons.edit, color: Color(0xFF38A8D8)),
                  onPressed: () => _abrirFormulario(e),
                ),
                IconButton(
                  tooltip: 'Eliminar',
                  icon: const Icon(Icons.delete, color: Color(0xFFE0405E)),
                  onPressed: () => _eliminar(e),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
