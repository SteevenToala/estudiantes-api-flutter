import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/estudiante.dart';

class ApiService {
	static const String baseUrl = "http://100.84.116.14:5197/api/estudiantes";
	static const Duration _timeout = Duration(seconds: 12);

	Future<List<Estudiante>> getAll() async {
		try {
			final res = await http.get(Uri.parse(baseUrl)).timeout(_timeout);
			if (res.statusCode != 200) {
				throw Exception(_buildHttpError('GET', res));
			}

			final decoded = jsonDecode(res.body);
			if (decoded is! List) {
				throw const FormatException('Respuesta inválida del servidor (se esperaba una lista).');
			}

			return decoded
					.whereType<Map<String, dynamic>>()
					.map(Estudiante.fromJson)
					.toList();
		} on TimeoutException {
			throw Exception('Tiempo de espera agotado. Verifica conexión y servidor.');
		} on SocketException {
			throw Exception('Sin conexión al servidor. Verifica red o URL del API.');
		} on FormatException catch (e) {
			throw Exception('Error de formato en datos recibidos: ${e.message}');
		} on http.ClientException catch (e) {
			throw Exception('Error de cliente HTTP: ${e.message}');
		}
	}

	Future<Estudiante> create(
		String cedula,
		String nombres,
		String apellidos,
		String direccion,
		DateTime fechaNacimiento,
	) async {
		try {
			final res = await http
					.post(
						Uri.parse(baseUrl),
						headers: {'Content-Type': 'application/json'},
						body: jsonEncode({
							'id': 0,
							'cedula': cedula,
							'nombres': nombres,
							'apellidos': apellidos,
							'direccion': direccion,
							'fechaNacimiento': fechaNacimiento.toIso8601String(),
						}),
					)
					.timeout(_timeout);

			if (res.statusCode != 201) {
				throw Exception(_buildHttpError('POST', res));
			}

			final decoded = jsonDecode(res.body);
			if (decoded is! Map<String, dynamic>) {
				throw const FormatException('Respuesta inválida del servidor.');
			}
			return Estudiante.fromJson(decoded);
		} on TimeoutException {
			throw Exception('Tiempo de espera agotado. Verifica conexión y servidor.');
		} on SocketException {
			throw Exception('Sin conexión al servidor. Verifica red o URL del API.');
		} on FormatException catch (e) {
			throw Exception('Error de formato en datos recibidos: ${e.message}');
		} on http.ClientException catch (e) {
			throw Exception('Error de cliente HTTP: ${e.message}');
		}
	}

	Future<void> update(Estudiante e) async {
		try {
			final res = await http
					.put(
						Uri.parse('$baseUrl/${e.id}'),
						headers: {'Content-Type': 'application/json'},
						body: jsonEncode(e.toJson()),
					)
					.timeout(_timeout);
			if (res.statusCode != 204) {
				throw Exception(_buildHttpError('PUT', res));
			}
		} on TimeoutException {
			throw Exception('Tiempo de espera agotado. Verifica conexión y servidor.');
		} on SocketException {
			throw Exception('Sin conexión al servidor. Verifica red o URL del API.');
		} on http.ClientException catch (e) {
			throw Exception('Error de cliente HTTP: ${e.message}');
		}
	}

	Future<void> delete(int id) async {
		try {
			final res = await http.delete(Uri.parse('$baseUrl/$id')).timeout(_timeout);
			if (res.statusCode != 204) {
				throw Exception(_buildHttpError('DELETE', res));
			}
		} on TimeoutException {
			throw Exception('Tiempo de espera agotado. Verifica conexión y servidor.');
		} on SocketException {
			throw Exception('Sin conexión al servidor. Verifica red o URL del API.');
		} on http.ClientException catch (e) {
			throw Exception('Error de cliente HTTP: ${e.message}');
		}
	}

	String _buildHttpError(String method, http.Response res) {
		String detail = res.body;
		if (detail.isNotEmpty) {
			try {
				final body = jsonDecode(detail);
				if (body is Map<String, dynamic> && body['message'] is String) {
					detail = body['message'] as String;
				}
			} catch (_) {
			}
		}

		return '$method falló (${res.statusCode})${detail.isEmpty ? '' : ': $detail'}';
	}
}