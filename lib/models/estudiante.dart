class Estudiante {
    final int id;
    final String cedula;
    final String nombres;
    final String apellidos;
    final String direccion;
    final DateTime fechaNacimiento;

    Estudiante({
        required this.id,
        required this.cedula,
        required this.nombres,
        required this.apellidos,
        required this.direccion,
        required this.fechaNacimiento,
    });

    factory Estudiante.fromJson(Map<String, dynamic> json) => Estudiante(
        id: _toInt(json['id']),
        cedula: _toStringValue(json['cedula']),
        nombres: _toStringValue(json['nombres']),
        apellidos: _toStringValue(json['apellidos']),
        direccion: _toStringValue(json['direccion']),
        fechaNacimiento: _toDate(json['fechaNacimiento']),
    );

    Map<String, dynamic> toJson() => {
        'id': id,
        'cedula': cedula,
        'nombres': nombres,
        'apellidos': apellidos,
        'direccion': direccion,
        'fechaNacimiento': fechaNacimiento.toIso8601String(),
    };

    int get edad {
        final hoy = DateTime.now();
        int years = hoy.year - fechaNacimiento.year;
        final birthdayThisYear = DateTime(hoy.year, fechaNacimiento.month, fechaNacimiento.day);
        if (hoy.isBefore(birthdayThisYear)) {
            years--;
        }
        return years < 0 ? 0 : years;
    }

    static int _toInt(dynamic value) {
        if (value is int) return value;
        if (value is String) return int.tryParse(value) ?? 0;
        return 0;
    }

    static String _toStringValue(dynamic value) {
        if (value == null) return '';
        return value.toString();
    }

    static DateTime _toDate(dynamic value) {
        if (value is String) {
            final parsed = DateTime.tryParse(value);
            if (parsed != null) return parsed;
        }

        if (value is DateTime) return value;

        return DateTime(1900, 1, 1);
    }
}