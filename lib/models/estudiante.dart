class Estudiante {
final int id;
final String cedula;
final String nombres;
final String apellidos;
final String direccion;
final int edad;

Estudiante({
required this.id,
required this.cedula,
required this.nombres,
required this.apellidos,
required this.direccion,
required this.edad,
});

factory Estudiante.fromJson(Map<String, dynamic> json) => Estudiante(
    id: json["id"],
    cedula: json["cedula"],
    nombres: json["nombres"],
    apellidos: json["apellidos"],
    direccion: json["direccion"],
    edad: json["edad"],
);

Map<String, dynamic> toJson() => {
    "id": id,
    "cedula": cedula,
    "nombres": nombres,
    "apellidos": apellidos,
    "direccion": direccion,
    "edad": edad,};
}