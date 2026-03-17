import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/estudiante.dart';
class ApiService {
 static const String baseUrl =
 "http://100.84.116.14:5197/api/estudiantes";


Future<List<Estudiante>> getAll() async {
final res = await
http.get(Uri.parse(baseUrl));
if (res.statusCode == 200) {
final list = jsonDecode(res.body) as List;
return list.map((e) => Estudiante.fromJson(e)).toList();
}
throw Exception("GET falló: ${res.statusCode}");
}


Future<Estudiante> create(String cedula, String nombres, String apellidos, String direccion, int edad) async {
final res = await http.post(
Uri.parse(baseUrl),
headers: {"Content-Type": "application/json"},
body: jsonEncode({"id": 0, "cedula": cedula, "nombres": nombres, "apellidos": apellidos, "direccion": direccion, "edad": edad}),
);
if (res.statusCode == 201) {
return Estudiante.fromJson(jsonDecode(res.body));
}
throw Exception("POST falló: ${res.statusCode} ${res.body}");
}


Future<void> update(Estudiante e) async {
final res = await http.put(
Uri.parse("$baseUrl/${e.id}"),
headers: {"Content-Type": "application/json"},
body: jsonEncode(e.toJson()),
);
if (res.statusCode != 204) {
throw Exception("PUT falló: ${res.statusCode} ${res.body}");
}
}

Future<void> delete(int id) async {
final res = await http.delete(Uri.parse("$baseUrl/$id"));
if (res.statusCode != 204) {
throw Exception("DELETE falló: ${res.statusCode} ${res.body}");
}
}
}