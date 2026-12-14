import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/estudiante.dart';

class ApiException implements Exception {
  final String mensaje;
  final Map<String, String> campos;

  ApiException(this.mensaje, [this.campos = const {}]);

  @override
  String toString() => mensaje;
}

class ApiService {
  // Se puede cambiar al compilar: flutter run --dart-define=API_URL=http://192.168.1.50:5000
  static const _urlDefinida = String.fromEnvironment('API_URL');

  // En web se usa localhost; en el emulador de Android, 10.0.2.2 apunta a la PC.
  static String get baseUrl {
    if (_urlDefinida.isNotEmpty) return _urlDefinida;
    if (kIsWeb) return 'http://localhost:5000';
    if (defaultTargetPlatform == TargetPlatform.android) return 'http://10.0.2.2:5000';
    return 'http://localhost:5000';
  }

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$baseUrl/api/estudiantes$path').replace(queryParameters: query);

  static const _headers = {'Content-Type': 'application/json'};

  Future<List<Estudiante>> listar({String busqueda = ''}) async {
    final res = await _enviar(() => _client.get(
          _uri('', busqueda.isEmpty ? null : {'q': busqueda}),
        ));
    final datos = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
    return datos.map((e) => Estudiante.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Estudiante> crear(Estudiante e) async {
    final res = await _enviar(() => _client.post(_uri(''), headers: _headers, body: jsonEncode(e.toJson())));
    return Estudiante.fromJson(jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>);
  }

  Future<Estudiante> actualizar(Estudiante e) async {
    final res = await _enviar(() => _client.put(
          _uri('/${e.numeroControl}'),
          headers: _headers,
          body: jsonEncode(e.toJson()),
        ));
    return Estudiante.fromJson(jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>);
  }

  Future<void> eliminar(String numeroControl) async {
    await _enviar(() => _client.delete(_uri('/$numeroControl')));
  }

  Future<http.Response> _enviar(Future<http.Response> Function() peticion) async {
    final http.Response res;
    try {
      res = await peticion().timeout(const Duration(seconds: 10));
    } catch (_) {
      throw ApiException('No se pudo conectar con el servidor ($baseUrl)');
    }
    if (res.statusCode >= 200 && res.statusCode < 300) return res;

    var mensaje = 'Error ${res.statusCode}';
    var campos = <String, String>{};
    try {
      final cuerpo = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      mensaje = (cuerpo['error'] as String?) ?? mensaje;
      final c = cuerpo['campos'];
      if (c is Map) campos = c.map((k, v) => MapEntry(k.toString(), v.toString()));
    } catch (_) {}
    throw ApiException(mensaje, campos);
  }
}
