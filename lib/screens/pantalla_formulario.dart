// =============================================================================
// Pràctica RA2_1_Ac1 - Formularis i navegació en Flutter
// Autor: Joel Roca AKA fr3g0nas
// =============================================================================
//
// PANTALLA 1: Formulari.
// Requisits que compleix:
//  - Formulari amb camps de text per al Nom i el Correu electrònic.
//  - Checkbox "Accepto els termes i condicions".
//  - DropdownButton per triar una ciutat d'una llista predefinida.
//  - Navegació a la segona pantalla (Navigator.push).
//  - Recepció del valor que retorna la segona pantalla quan es tanca.
import 'package:flutter/material.dart';

import 'pantalla_resumen.dart';

/// StatefulWidget perquè les dades del formulari (checkbox, ciutat,
/// resultat retornat...) canvien i la pantalla s'ha de tornar a dibuixar.
class PantallaFormulario extends StatefulWidget {
  const PantallaFormulario({super.key});

  @override
  State<PantallaFormulario> createState() => _PantallaFormularioState();
}

class _PantallaFormularioState extends State<PantallaFormulario> {
  // Clau global que identifica el Form. Permet cridar validate()
  // per executar tots els 'validator' dels camps alhora.
  final _formKey = GlobalKey<FormState>();

  // Controladors: guarden el text de cada camp i ens permeten llegir-lo.
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();

  // Llista predefinida d'opcions per al DropdownButton.
  static const List<String> ciudades = [
    'Barcelona',
    'Girona',
    'Lleida',
    'Tarragona',
    'Montblanc',
  ];

  // Estat del Checkbox (comença desmarcat).
  bool _aceptaTerminos = false;

  // Ciutat seleccionada. És nullable (String?) perquè al principi no n'hi ha
  // cap de triada i el Dropdown mostra el text 'hint'.
  String? _ciudadSeleccionada;

  // Missatges d'error propis per al Checkbox i el Dropdown, que no són
  // camps de formulari "FormField" i per tant no tenen 'validator'.
  String? _errorTerminos;
  String? _errorCiudad;

  // Valor retornat per la segona pantalla (null si encara no n'ha tornat cap).
  String? _resultado;

  @override
  void dispose() {
    // Alliberem els controladors quan la pantalla es destrueix
    // per no deixar memòria ocupada.
    _nombreController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  /// Valida el nom: no pot estar buit.
  String? _validarNombre(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Introduce tu nombre';
    }
    return null; // null = el camp és correcte
  }

  /// Valida el correu amb una expressió regular senzilla: text@text.text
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

  /// S'executa en prémer "Enviar".
  /// És 'async' perquè espera (await) que la segona pantalla es tanqui.
  Future<void> _enviar() async {
    // 1) Validem els camps de text del Form.
    final textosOk = _formKey.currentState!.validate();

    // 2) Validem a mà el Checkbox i el Dropdown i guardem els errors.
    setState(() {
      _errorTerminos = _aceptaTerminos
          ? null
          : 'Debes aceptar los términos y condiciones';
      _errorCiudad = _ciudadSeleccionada == null ? 'Elige una ciudad' : null;
    });

    // Si alguna cosa falla, no naveguem.
    if (!textosOk || _errorTerminos != null || _errorCiudad != null) return;

    // 3) Naveguem a la segona pantalla i li passem les dades pel
    //    constructor. Navigator.push retorna un Future que es completa
    //    quan la segona pantalla fa Navigator.pop(context, valor).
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

    // 'mounted' comprova que aquesta pantalla encara existeix després de
    // l'await, abans de cridar setState.
    if (!mounted) return;

    // 4) Guardem el valor retornat. Si l'usuari torna amb la fletxa
    //    enrere del sistema, pop() no envia res i arriba null.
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
      // SingleChildScrollView evita que el contingut es desbordi quan apareix
      // el teclat i la pantalla queda petita.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---------- Camp NOM ----------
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

              // ---------- Camp CORREU ----------
              TextFormField(
                key: const Key('campoEmail'),
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress, // teclat amb @
                validator: _validarEmail,
              ),
              const SizedBox(height: 16),

              // ---------- DROPDOWNBUTTON (Ciutat) ----------
              // InputDecorator li dona el mateix aspecte que els camps de text
              // i permet mostrar el text d'error a sota.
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
                    value: _ciudadSeleccionada, // opció que es mostra
                    hint: const Text('Selecciona una ciudad'),
                    isExpanded: true,
                    isDense: true,
                    // Convertim cada String de la llista en un element
                    // del menú desplegable.
                    items: ciudades
                        .map(
                          (c) => DropdownMenuItem<String>(
                            value: c,
                            child: Text(c),
                          ),
                        )
                        .toList(),
                    // Quan l'usuari tria una opció, guardem el valor
                    // i redibuixem amb setState.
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

              // ---------- CHECKBOX (Termes) ----------
              Row(
                children: [
                  Checkbox(
                    key: const Key('checkboxTerminos'),
                    value: _aceptaTerminos,
                    // onChanged rep el nou valor (bool?).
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
              // Missatge d'error del checkbox (només si n'hi ha).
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

              // ---------- BOTÓ ENVIAR ----------
              FilledButton.icon(
                key: const Key('botonEnviar'),
                onPressed: _enviar,
                icon: const Icon(Icons.send),
                label: const Text('Enviar'),
              ),
              const SizedBox(height: 24),

              // ---------- RESULTAT RETORNAT PER LA PANTALLA 2 ----------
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
