import 'dart:convert';

import 'package:crud_estudiantes/models/estudiante.dart';
import 'package:crud_estudiantes/services/api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const json = {
    'id': 1,
    'numero_control': '226W0001',
    'nombre': 'Ana',
    'apellidos': 'López',
    'carrera': 'ISC',
    'semestre': 5,
    'email': null,
  };

  test('convierte desde y hacia JSON', () {
    final e = Estudiante.fromJson(json);
    expect(e.nombreCompleto, 'Ana López');
    expect(e.toJson()['numero_control'], '226W0001');
    expect(e.toJson()['email'], isNull);
  });

  test('listar lee la respuesta del API con acentos', () async {
    final api = ApiService(
      client: MockClient((req) async {
        expect(req.url.path, '/api/estudiantes');
        return http.Response.bytes(utf8.encode(jsonEncode([json])), 200);
      }),
    );
    final lista = await api.listar();
    expect(lista.single.apellidos, 'López');
  });

  test('los errores del API se convierten en ApiException', () async {
    final api = ApiService(
      client: MockClient((_) async => http.Response.bytes(
            utf8.encode(jsonEncode({'error': 'Datos inválidos', 'campos': {'semestre': 'Debe ser un número entre 1 y 14'}})),
            400,
          )),
    );
    expect(
      () => api.crear(Estudiante.fromJson(json)),
      throwsA(isA<ApiException>().having((e) => e.campos['semestre'], 'campo', isNotNull)),
    );
  });
}
