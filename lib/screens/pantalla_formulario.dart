// PANTALLA 1: Formulario.
// Requisitos que cubre:
//  - Formulario con campos de texto para Nombre y Correo electrónico.
//  - Checkbox "Acepto los términos y condiciones".
//  - DropdownButton para elegir una ciudad de una lista predefinida.
//  - Navegación a la segunda pantalla (Navigator.push).
//  - Recepción del valor que devuelve la segunda pantalla al cerrarse.
import 'package:flutter/material.dart';

import 'pantalla_resumen.dart';

/// StatefulWidget porque los datos del formulario (checkbox, ciudad,
/// resultado devuelto...) cambian y la pantalla se tiene que redibujar.
class PantallaFormulario extends StatefulWidget {
  const PantallaFormulario({super.key});

  @override
  State<PantallaFormulario> createState() => _PantallaFormularioState();
}

class _PantallaFormularioState extends State<PantallaFormulario> {
  // Clave global que identifica el Form. Permite llamar a validate()
  // para ejecutar todos los 'validator' de los campos a la vez.
  final _formKey = GlobalKey<FormState>();

  // Controladores: guardan y nos permiten leer el texto de cada campo.
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();

  // Lista predefinida de opciones para el DropdownButton.
  static const List<String> ciudades = [
    'Barcelona',
    'Girona',
    'Lleida',
    'Tarragona',
    'Montblanc',
  ];

  // Estado del Checkbox (empieza sin marcar).
  bool _aceptaTerminos = false;

  // Ciudad seleccionada. Es nullable (String?) porque al principio no hay
  // ninguna elegida y el Dropdown muestra el texto 'hint'.
  String? _ciudadSeleccionada;

  // Mensajes de error propios para el Checkbox y el Dropdown, que no son
  // campos de formulario "FormField" y por tanto no tienen 'validator'.
  String? _errorTerminos;
  String? _errorCiudad;

  // Valor devuelto por la segunda pantalla (null si aún no ha vuelto nada).
  String? _resultado;

  @override
  void dispose() {
    // Liberamos los controladores cuando la pantalla se destruye
    // para no dejar memoria ocupada.
    _nombreController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  /// Valida el nombre: no puede estar vacío.
  String? _validarNombre(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Introduce tu nombre';
    }
    return null; // null = el campo es correcto
  }

  /// Valida el correo con una expresión regular sencilla: texto@texto.texto
  String? _validarEmail(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Introduce tu correo electrónico';
    }
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(valor.trim())) {
      return 'El correo no es válido';
    }
    return null;
  }

  /// Se ejecuta al pulsar "Enviar".
  /// Es 'async' porque espera (await) a que la segunda pantalla se cierre.
  Future<void> _enviar() async {
    // 1) Validamos los campos de texto del Form.
    final textosOk = _formKey.currentState!.validate();

    // 2) Validamos a mano el Checkbox y el Dropdown y guardamos los errores.
    setState(() {
      _errorTerminos =
          _aceptaTerminos ? null : 'Debes aceptar los términos y condiciones';
      _errorCiudad = _ciudadSeleccionada == null ? 'Elige una ciudad' : null;
    });

    // Si algo falla, no navegamos.
    if (!textosOk || _errorTerminos != null || _errorCiudad != null) return;

    // 3) Navegamos a la segunda pantalla pasándole los datos por el
    //    constructor. Navigator.push devuelve un Future que se completa
    //    cuando la segunda pantalla hace Navigator.pop(context, valor).
    final String? valorDevuelto = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => PantallaResumen(
          nombre: _nombreController.text.trim(),
          email: _emailController.text.trim(),
          ciudad: _ciudadSeleccionada!,
        ),
      ),
    );

    // 'mounted' comprueba que esta pantalla sigue existiendo después del
    // await, antes de llamar a setState.
    if (!mounted) return;

    // 4) Guardamos el valor devuelto. Si el usuario vuelve con la flecha
    //    atrás del sistema, pop() no envía nada y llega null.
    setState(() {
      _resultado = valorDevuelto ?? 'Sin respuesta (has vuelto atrás)';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Formulario de registro'),
      ),
      // SingleChildScrollView evita el desbordamiento cuando aparece el
      // teclado y la pantalla se queda pequeña.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---------- Campo NOMBRE ----------
              TextFormField(
                key: const Key('campoNombre'),
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
                validator: _validarNombre,
              ),
              const SizedBox(height: 16),

              // ---------- Campo CORREO ----------
              TextFormField(
                key: const Key('campoEmail'),
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress, // teclado con @
                validator: _validarEmail,
              ),
              const SizedBox(height: 16),

              // ---------- DROPDOWNBUTTON (Ciudad) ----------
              // InputDecorator le da el mismo aspecto que los campos de texto
              // y permite mostrar el texto de error debajo.
              InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Ciudad',
                  prefixIcon: const Icon(Icons.location_city),
                  border: const OutlineInputBorder(),
                  errorText: _errorCiudad,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    key: const Key('dropdownCiudad'),
                    value: _ciudadSeleccionada, // opción mostrada
                    hint: const Text('Selecciona una ciudad'),
                    isExpanded: true,
                    isDense: true,
                    // Convertimos cada String de la lista en un elemento
                    // del menú desplegable.
                    items: ciudades
                        .map((c) => DropdownMenuItem<String>(
                              value: c,
                              child: Text(c),
                            ))
                        .toList(),
                    // Cuando el usuario elige una opción, guardamos el valor
                    // y redibujamos con setState.
                    onChanged: (valor) {
                      setState(() {
                        _ciudadSeleccionada = valor;
                        _errorCiudad = null;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // ---------- CHECKBOX (Términos) ----------
              Row(
                children: [
                  Checkbox(
                    key: const Key('checkboxTerminos'),
                    value: _aceptaTerminos,
                    // onChanged recibe el nuevo valor (bool?).
                    onChanged: (valor) {
                      setState(() {
                        _aceptaTerminos = valor ?? false;
                        if (_aceptaTerminos) _errorTerminos = null;
                      });
                    },
                  ),
                  const Expanded(
                    child: Text('Acepto los términos y condiciones'),
                  ),
                ],
              ),
              // Mensaje de error del checkbox (solo si existe).
              if (_errorTerminos != null)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(
                    _errorTerminos!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                ),
              const SizedBox(height: 24),

              // ---------- BOTÓN ENVIAR ----------
              FilledButton.icon(
                key: const Key('botonEnviar'),
                onPressed: _enviar,
                icon: const Icon(Icons.send),
                label: const Text('Enviar'),
              ),
              const SizedBox(height: 24),

              // ---------- RESULTADO DEVUELTO POR LA PANTALLA 2 ----------
              if (_resultado != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.reply),
                    title: const Text('Respuesta de la segunda pantalla'),
                    subtitle: Text(
                      _resultado!,
                      key: const Key('textoResultado'),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
