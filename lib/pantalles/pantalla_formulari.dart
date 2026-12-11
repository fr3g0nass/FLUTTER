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

import 'pantalla_resum.dart';

/// StatefulWidget perquè les dades del formulari (checkbox, ciutat,
/// resultat retornat...) canvien i la pantalla s'ha de tornar a dibuixar.
class PantallaFormulari extends StatefulWidget {
  const PantallaFormulari({super.key});

  @override
  State<PantallaFormulari> createState() => _PantallaFormulariState();
}

class _PantallaFormulariState extends State<PantallaFormulari> {
  // Clau global que identifica el Form. Permet cridar validate()
  // per executar tots els 'validator' dels camps alhora.
  final _clauFormulari = GlobalKey<FormState>();

  // Controladors: guarden el text de cada camp i ens permeten llegir-lo.
  final _controladorNom = TextEditingController();
  final _controladorCorreu = TextEditingController();

  // Llista predefinida d'opcions per al DropdownButton.
  static const List<String> ciutats = [
    'Barcelona',
    'Girona',
    'Lleida',
    'Tarragona',
    'Montblanc',
  ];

  // Estat del Checkbox (comença desmarcat).
  bool _acceptaTermes = false;

  // Ciutat seleccionada. És nullable (String?) perquè al principi no n'hi ha
  // cap de triada i el Dropdown mostra el text 'hint'.
  String? _ciutatSeleccionada;

  // Missatges d'error propis per al Checkbox i el Dropdown, que no són
  // camps de formulari "FormField" i per tant no tenen 'validator'.
  String? _errorTermes;
  String? _errorCiutat;

  // Valor retornat per la segona pantalla (null si encara no n'ha tornat cap).
  String? _resultat;

  @override
  void dispose() {
    // Alliberem els controladors quan la pantalla es destrueix
    // per no deixar memòria ocupada.
    _controladorNom.dispose();
    _controladorCorreu.dispose();
    super.dispose();
  }

  /// Valida el nom: no pot estar buit.
  String? _validarNom(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Introdueix el teu nom';
    }
    return null; // null = el camp és correcte
  }

  /// Valida el correu amb una expressió regular senzilla: text@text.text
  String? _validarCorreu(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Introdueix el teu correu electronic';
    }
    final expressio = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!expressio.hasMatch(valor.trim())) {
      return 'El correu no es valid';
    }
    return null;
  }

  /// S'executa en prémer "Enviar".
  /// És 'async' perquè espera (await) que la segona pantalla es tanqui.
  Future<void> _enviar() async {
    // 1) Validem els camps de text del Form.
    final textosCorrectes = _clauFormulari.currentState!.validate();

    // 2) Validem a mà el Checkbox i el Dropdown i guardem els errors.
    setState(() {
      _errorTermes = _acceptaTermes
          ? null
          : 'Has d\'acceptar els termes i condicions';
      _errorCiutat = _ciutatSeleccionada == null ? 'Tria una ciutat' : null;
    });

    // Si alguna cosa falla, no naveguem.
    if (!textosCorrectes || _errorTermes != null || _errorCiutat != null) {
      return;
    }

    // 3) Naveguem a la segona pantalla i li passem les dades pel
    //    constructor. Navigator.push retorna un Future que es completa
    //    quan la segona pantalla fa Navigator.pop(context, valor).
    final String? valorRetornat = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => PantallaResum(
          nom: _controladorNom.text.trim(),
          correu: _controladorCorreu.text.trim(),
          ciutat: _ciutatSeleccionada!,
        ),
      ),
    );

    // 'mounted' comprova que aquesta pantalla encara existeix després de
    // l'await, abans de cridar setState.
    if (!mounted) return;

    // 4) Guardem el valor retornat. Si l'usuari torna amb la fletxa
    //    enrere del sistema, pop() no envia res i arriba null.
    setState(() {
      _resultat = valorRetornat ?? 'Sense resposta (has tornat enrere)';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Formulari de registre'),
      ),
      // SingleChildScrollView evita que el contingut es desbordi quan apareix
      // el teclat i la pantalla queda petita.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _clauFormulari,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---------- Camp NOM ----------
              TextFormField(
                key: const Key('campNom'),
                controller: _controladorNom,
                decoration: const InputDecoration(
                  labelText: 'Nom',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
                validator: _validarNom,
              ),
              const SizedBox(height: 16),

              // ---------- Camp CORREU ----------
              TextFormField(
                key: const Key('campCorreu'),
                controller: _controladorCorreu,
                decoration: const InputDecoration(
                  labelText: 'Correu electronic',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress, // teclat amb @
                validator: _validarCorreu,
              ),
              const SizedBox(height: 16),

              // ---------- DROPDOWNBUTTON (Ciutat) ----------
              // InputDecorator li dona el mateix aspecte que els camps de text
              // i permet mostrar el text d'error a sota.
              InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Ciutat',
                  prefixIcon: const Icon(Icons.location_city),
                  border: const OutlineInputBorder(),
                  errorText: _errorCiutat,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    key: const Key('desplegableCiutat'),
                    value: _ciutatSeleccionada, // opció que es mostra
                    hint: const Text('Selecciona una ciutat'),
                    isExpanded: true,
                    isDense: true,
                    // Convertim cada String de la llista en un element
                    // del menú desplegable.
                    items: ciutats
                        .map(
                          (ciutat) => DropdownMenuItem<String>(
                            value: ciutat,
                            child: Text(ciutat),
                          ),
                        )
                        .toList(),
                    // Quan l'usuari tria una opció, guardem el valor
                    // i redibuixem amb setState.
                    onChanged: (valor) {
                      setState(() {
                        _ciutatSeleccionada = valor;
                        _errorCiutat = null;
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
                    key: const Key('checkboxTermes'),
                    value: _acceptaTermes,
                    // onChanged rep el nou valor (bool?).
                    onChanged: (valor) {
                      setState(() {
                        _acceptaTermes = valor ?? false;
                        if (_acceptaTermes) _errorTermes = null;
                      });
                    },
                  ),
                  const Expanded(
                    child: Text('Accepto els termes i condicions'),
                  ),
                ],
              ),
              // Missatge d'error del checkbox (només si n'hi ha).
              if (_errorTermes != null)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(
                    _errorTermes!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                ),
              const SizedBox(height: 24),

              // ---------- BOTÓ ENVIAR ----------
              FilledButton.icon(
                key: const Key('botoEnviar'),
                onPressed: _enviar,
                icon: const Icon(Icons.send),
                label: const Text('Enviar'),
              ),
              const SizedBox(height: 24),

              // ---------- RESULTAT RETORNAT PER LA PANTALLA 2 ----------
              if (_resultat != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.reply),
                    title: const Text('Resposta de la segona pantalla'),
                    subtitle: Text(_resultat!, key: const Key('textResultat')),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
