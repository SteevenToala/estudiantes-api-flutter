import 'package:flutter/material.dart';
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
		final result = await Navigator.push<Map<String, dynamic>>(
			context,
			MaterialPageRoute(
				builder: (_) => EstudianteForm(estudiante: estudiante),
			),
		);

		if (result == null) return;

		try {
			if (estudiante == null) {
				await api.create(
					result['cedula'] as String,
					result['nombres'] as String,
					result['apellidos'] as String,
					result['direccion'] as String,
					result['edad'] as int,
				);
			} else {
				final updated = Estudiante(
					id: estudiante.id,
					cedula: result['cedula'] as String,
					nombres: result['nombres'] as String,
					apellidos: result['apellidos'] as String,
					direccion: result['direccion'] as String,
					edad: result['edad'] as int,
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
												'Cédula: ${e.cedula} | Edad: ${e.edad}\nDirección: ${e.direccion}',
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

	const EstudianteForm({super.key, this.estudiante});

	@override
	State<EstudianteForm> createState() => _EstudianteFormState();
}

class _EstudianteFormState extends State<EstudianteForm> {
	final _formKey = GlobalKey<FormState>();
	final cedulaCtrl = TextEditingController();
	final nombresCtrl = TextEditingController();
	final apellidosCtrl = TextEditingController();
	final direccionCtrl = TextEditingController();
	final edadCtrl = TextEditingController();

	@override
	void initState() {
		super.initState();
		final e = widget.estudiante;
		if (e != null) {
			cedulaCtrl.text = e.cedula;
			nombresCtrl.text = e.nombres;
			apellidosCtrl.text = e.apellidos;
			direccionCtrl.text = e.direccion;
			edadCtrl.text = e.edad.toString();
		}
	}

	@override
	void dispose() {
		cedulaCtrl.dispose();
		nombresCtrl.dispose();
		apellidosCtrl.dispose();
		direccionCtrl.dispose();
		edadCtrl.dispose();
		super.dispose();
	}

	void guardar() {
		if (!_formKey.currentState!.validate()) {
			return;
		}

		Navigator.pop(context, {
			'cedula': cedulaCtrl.text.trim(),
			'nombres': nombresCtrl.text.trim(),
			'apellidos': apellidosCtrl.text.trim(),
			'direccion': direccionCtrl.text.trim(),
			'edad': int.parse(edadCtrl.text.trim()),
		});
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
					child: ListView(
						children: [
							TextFormField(
								controller: cedulaCtrl,
								decoration: const InputDecoration(labelText: 'Cédula'),
								validator: (v) =>
										(v == null || v.trim().isEmpty) ? 'Ingresa una cédula' : null,
							),
							TextFormField(
								controller: nombresCtrl,
								decoration: const InputDecoration(labelText: 'Nombres'),
								validator: (v) =>
										(v == null || v.trim().isEmpty) ? 'Ingresa los nombres' : null,
							),
							TextFormField(
								controller: apellidosCtrl,
								decoration: const InputDecoration(labelText: 'Apellidos'),
								validator: (v) =>
										(v == null || v.trim().isEmpty) ? 'Ingresa los apellidos' : null,
							),
							TextFormField(
								controller: direccionCtrl,
								decoration: const InputDecoration(labelText: 'Dirección'),
								validator: (v) =>
										(v == null || v.trim().isEmpty) ? 'Ingresa una dirección' : null,
							),
							TextFormField(
								controller: edadCtrl,
								decoration: const InputDecoration(labelText: 'Edad'),
								keyboardType: TextInputType.number,
								validator: (v) {
									final val = int.tryParse((v ?? '').trim());
									if (val == null) return 'Edad inválida';
									if (val <= 0) return 'La edad debe ser mayor a 0';
									return null;
								},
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