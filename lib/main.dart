import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/estudiante.dart';
import 'services/api_service.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
	const MyApp({super.key});

	@override
	Widget build(BuildContext context) {
		return const MaterialApp(
			debugShowCheckedModeBanner: false,
			home: EstudiantesPage(),
		);
	}
}

class EstudiantesPage extends StatefulWidget {
	const EstudiantesPage({super.key});

	@override
	State<EstudiantesPage> createState() => _EstudiantesPageState();
}

class _EstudiantesPageState extends State<EstudiantesPage> {
	final ApiService api = ApiService();
	List<Estudiante> estudiantes = [];
	bool isLoading = true;

	@override
	void initState() {
		super.initState();
		cargarEstudiantes();
	}

	Future<void> cargarEstudiantes() async {
		if (mounted) {
			setState(() => isLoading = true);
		}

		try {
			final data = await api.getAll();
			if (!mounted) return;
			setState(() {
				estudiantes = data;
				isLoading = false;
			});
		} catch (e) {
			if (!mounted) return;
			setState(() => isLoading = false);
			ScaffoldMessenger.of(context).showSnackBar(
				SnackBar(content: Text('Error al cargar: $e')),
			);
		}
	}

	Future<void> eliminarEstudiante(int id) async {
		try {
			await api.delete(id);
			await cargarEstudiantes();
		} catch (e) {
			if (!mounted) return;
			ScaffoldMessenger.of(context).showSnackBar(
				SnackBar(content: Text('Error al eliminar: $e')),
			);
		}
	}

	Future<void> abrirFormulario({Estudiante? estudiante}) async {
		final existingCedulas = estudiantes
				.where((x) => estudiante == null || x.id != estudiante.id)
				.map((x) => x.cedula.trim())
				.toSet();

		final result = await Navigator.push<Map<String, dynamic>>(
			context,
			MaterialPageRoute(
				builder: (_) => EstudianteForm(
					estudiante: estudiante,
					existingCedulas: existingCedulas,
				),
			),
		);

		if (result == null) return;

		final cedula = (result['cedula'] as String?)?.trim();
		final nombres = (result['nombres'] as String?)?.trim();
		final apellidos = (result['apellidos'] as String?)?.trim();
		final direccion = (result['direccion'] as String?)?.trim();
		final fechaNacimiento = result['fechaNacimiento'] is DateTime
				? result['fechaNacimiento'] as DateTime
				: null;

		if (cedula == null ||
				nombres == null ||
				apellidos == null ||
				direccion == null ||
				fechaNacimiento == null) {
			if (!mounted) return;
			ScaffoldMessenger.of(context).showSnackBar(
				const SnackBar(content: Text('Datos inválidos. Intenta nuevamente.')),
			);
			return;
		}

		try {
			if (estudiante == null) {
				await api.create(
					cedula,
					nombres,
					apellidos,
					direccion,
					fechaNacimiento,
				);
			} else {
				final updated = Estudiante(
					id: estudiante.id,
					cedula: cedula,
					nombres: nombres,
					apellidos: apellidos,
					direccion: direccion,
					fechaNacimiento: fechaNacimiento,
				);
				await api.update(updated);
			}
			await cargarEstudiantes();
		} catch (e) {
			if (!mounted) return;
			ScaffoldMessenger.of(context).showSnackBar(
				SnackBar(content: Text('Error al guardar: $e')),
			);
		}
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			appBar: AppBar(title: const Text('CRUD Estudiantes')),
			bottomNavigationBar: Padding(
				padding: const EdgeInsets.all(12),
				child: ElevatedButton(
					onPressed: cargarEstudiantes,
					child: const Text('Recargar'),
				),
			),
			floatingActionButton: FloatingActionButton(
				onPressed: () => abrirFormulario(),
				child: const Icon(Icons.add),
			),
			body: isLoading
					? const Center(child: CircularProgressIndicator())
					: estudiantes.isEmpty
							? const Center(child: Text('No hay estudiantes'))
							: ListView.builder(
									itemCount: estudiantes.length,
									itemBuilder: (context, index) {
										final e = estudiantes[index];
										return ListTile(
											title: Text('${e.nombres} ${e.apellidos}'),
											subtitle: Text(
													'Cédula: ${e.cedula} | Edad: ${e.edad}\nNacimiento: ${_formatDate(e.fechaNacimiento)}\nDirección: ${e.direccion}',
											),
												isThreeLine: true,
											onTap: () => abrirFormulario(estudiante: e),
											trailing: IconButton(
												icon: const Icon(Icons.delete),
												onPressed: () => eliminarEstudiante(e.id),
											),
										);
									},
								),
		);
	}
}

class EstudianteForm extends StatefulWidget {
	final Estudiante? estudiante;
	final Set<String> existingCedulas;

	const EstudianteForm({
		super.key,
		this.estudiante,
		this.existingCedulas = const {},
	});

	@override
	State<EstudianteForm> createState() => _EstudianteFormState();
}

class _EstudianteFormState extends State<EstudianteForm> {
	final _formKey = GlobalKey<FormState>();
	final cedulaCtrl = TextEditingController();
	final nombresCtrl = TextEditingController();
	final apellidosCtrl = TextEditingController();
	final direccionCtrl = TextEditingController();
	DateTime? fechaNacimiento;

	@override
	void initState() {
		super.initState();
		final e = widget.estudiante;
		if (e != null) {
			cedulaCtrl.text = e.cedula;
			nombresCtrl.text = e.nombres;
			apellidosCtrl.text = e.apellidos;
			direccionCtrl.text = e.direccion;
			fechaNacimiento = e.fechaNacimiento;
		}
	}

	@override
	void dispose() {
		cedulaCtrl.dispose();
		nombresCtrl.dispose();
		apellidosCtrl.dispose();
		direccionCtrl.dispose();
		super.dispose();
	}

	void guardar() {
		if (!_formKey.currentState!.validate()) {
			return;
		}

		if (fechaNacimiento == null) {
			ScaffoldMessenger.of(context).showSnackBar(
				const SnackBar(content: Text('Selecciona una fecha de nacimiento válida')),
			);
			return;
		}

		Navigator.pop(context, {
			'cedula': cedulaCtrl.text.trim(),
			'nombres': nombresCtrl.text.trim(),
			'apellidos': apellidosCtrl.text.trim(),
			'direccion': direccionCtrl.text.trim(),
			'fechaNacimiento': fechaNacimiento,
		});
	}

	Future<void> seleccionarFechaNacimiento() async {
		final now = DateTime.now();
		final initial = fechaNacimiento ?? DateTime(now.year - 18, now.month, now.day);
		final picked = await showDatePicker(
			context: context,
			initialDate: initial,
			firstDate: DateTime(now.year - 120, 1, 1),
			lastDate: now,
		);

		if (picked != null) {
			setState(() {
				fechaNacimiento = picked;
			});
		}
	}

	@override
	Widget build(BuildContext context) {
		final isEdit = widget.estudiante != null;
		return Scaffold(
			appBar: AppBar(
				title: Text(isEdit ? 'Editar Estudiante' : 'Nuevo Estudiante'),
			),
			body: Padding(
				padding: const EdgeInsets.all(16),
				child: Form(
					key: _formKey,
					autovalidateMode: AutovalidateMode.onUserInteraction,
					child: ListView(
						children: [
							TextFormField(
								controller: cedulaCtrl,
								maxLength: 10,
								keyboardType: TextInputType.number,
								inputFormatters: [
									FilteringTextInputFormatter.digitsOnly,
									LengthLimitingTextInputFormatter(10),
								],
								decoration: const InputDecoration(labelText: 'Cédula'),
								onChanged: (_) => _formKey.currentState?.validate(),
								validator: (v) {
									final value = (v ?? '').trim();
									if (value.isEmpty) return 'Ingresa una cédula';
									if (value.length != 10) return 'La cédula debe tener 10 dígitos';
									if (!_esCedulaEcuatorianaValida(value)) {
										return 'La cédula no es válida';
									}
									if (widget.existingCedulas.contains(value)) {
										return 'La cédula ya existe';
									}
									return null;
								},
							),
							TextFormField(
								controller: nombresCtrl,
								maxLength: 100,
								decoration: const InputDecoration(labelText: 'Nombres'),
								validator: (v) {
									final value = (v ?? '').trim();
									if (value.isEmpty) return 'Ingresa los nombres';
									if (value.length > 100) return 'Máximo 100 caracteres';
									return null;
								},
							),
							TextFormField(
								controller: apellidosCtrl,
								maxLength: 100,
								decoration: const InputDecoration(labelText: 'Apellidos'),
								validator: (v) {
									final value = (v ?? '').trim();
									if (value.isEmpty) return 'Ingresa los apellidos';
									if (value.length > 100) return 'Máximo 100 caracteres';
									return null;
								},
							),
							TextFormField(
								controller: direccionCtrl,
								maxLength: 100,
								decoration: const InputDecoration(labelText: 'Dirección'),
								validator: (v) {
									final value = (v ?? '').trim();
									if (value.isEmpty) return 'Ingresa una dirección';
									if (value.length > 100) return 'Máximo 100 caracteres';
									return null;
								},
							),
							ListTile(
								contentPadding: EdgeInsets.zero,
								title: const Text('Fecha de nacimiento'),
								subtitle: Text(
									fechaNacimiento == null
										? 'No seleccionada'
										: _formatDate(fechaNacimiento!),
								),
								trailing: const Icon(Icons.calendar_today),
								onTap: seleccionarFechaNacimiento,
							),
							if (fechaNacimiento != null)
								Padding(
									padding: const EdgeInsets.only(bottom: 8),
									child: Text('Edad calculada: ${_calcularEdad(fechaNacimiento!)} años'),
								),
							const SizedBox(height: 20),
							ElevatedButton(
								onPressed: guardar,
								child: const Text('Guardar'),
							),
						],
					),
				),
			),
		);
	}
}

String _formatDate(DateTime date) {
	final d = date.day.toString().padLeft(2, '0');
	final m = date.month.toString().padLeft(2, '0');
	final y = date.year.toString();
	return '$d/$m/$y';
}

int _calcularEdad(DateTime fechaNacimiento) {
	final hoy = DateTime.now();
	int years = hoy.year - fechaNacimiento.year;
	final cumpleEsteAnio = DateTime(hoy.year, fechaNacimiento.month, fechaNacimiento.day);
	if (hoy.isBefore(cumpleEsteAnio)) {
		years--;
	}
	return years < 0 ? 0 : years;
}

bool _esCedulaEcuatorianaValida(String cedula) {
	if (cedula.length != 10 || !RegExp(r'^\d{10}$').hasMatch(cedula)) {
		return false;
	}

	final provincia = int.parse(cedula.substring(0, 2));
	final tercerDigito = int.parse(cedula[2]);
	if (provincia < 1 || provincia > 24) {
		return false;
	}
	if (tercerDigito >= 6) {
		return false;
	}

	int suma = 0;
	for (int i = 0; i < 9; i++) {
		int valor = int.parse(cedula[i]);
		if (i.isEven) {
			valor *= 2;
			if (valor > 9) valor -= 9;
		}
		suma += valor;
	}

	final digitoVerificadorCalculado = (10 - (suma % 10)) % 10;
	final digitoVerificador = int.parse(cedula[9]);
	return digitoVerificadorCalculado == digitoVerificador;
}