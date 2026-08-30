import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_config.dart';
import '../controllers/preferences_controller.dart';
import 'about_adaptation_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _sucursalController;

  static const List<String> _sucursales = <String>[
    'Tienda Central',
    'Sucursal Norte',
    'Sucursal Sur',
    'Almacén General',
  ];

  @override
  void initState() {
    super.initState();
    final prefs = context.read<PreferencesController>();
    _nameController = TextEditingController(text: prefs.name);
    _sucursalController = TextEditingController(
      text: prefs.sucursal.isEmpty ? _sucursales[0] : prefs.sucursal,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _sucursalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preferences = context.watch<PreferencesController>();
    final config = context.watch<AppConfig>();

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes y Preferencias')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          // ── Datos del dueño ───────────────────────────────
          Text(
            'Perfil del vendedor',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Tu nombre',
              hintText: 'Ej: Rodrigo Mamani',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),

          // ── Sucursal ──────────────────────────────────────
          DropdownButtonFormField<String>(
            initialValue: _sucursales.contains(_sucursalController.text)
                ? _sucursalController.text
                : _sucursales[0],
            decoration: const InputDecoration(
              labelText: 'Sucursal asignada',
              prefixIcon: Icon(Icons.store_outlined),
              border: OutlineInputBorder(),
            ),
            items: _sucursales.map((s) {
              return DropdownMenuItem<String>(value: s, child: Text(s));
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                _sucursalController.text = value;
              }
            },
          ),
          const SizedBox(height: 14),

          FilledButton.icon(
            onPressed: () async {
              await preferences.setName(_nameController.text);
              await preferences.setSucursal(_sucursalController.text);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Perfil guardado localmente'),
                  ),
                );
              }
            },
            icon: const Icon(Icons.save),
            label: const Text('Guardar perfil'),
          ),

          const Divider(height: 36),

          // ── Apariencia ───────────────────────────────────
          Text(
            'Apariencia',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          SwitchListTile(
            value: preferences.darkMode,
            title: const Text('Tema oscuro'),
            subtitle: const Text('Cambia entre claro y oscuro'),
            secondary: const Icon(Icons.dark_mode_outlined),
            onChanged: preferences.setDarkMode,
          ),

          const Divider(height: 36),

          // ── Info del sistema ──────────────────────────────
          Text(
            'Sistema',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.settings_input_component),
            title: Text('Modo: ${config.modeLabel}'),
            subtitle: const Text('DEMO = datos locales | SUPABASE = en línea'),
          ),
          const SizedBox(height: 8),

          // ── Acceso rápido a la Adaptación ────────────────
          OutlinedButton.icon(
            onPressed: () {
              Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const AboutAdaptationScreen(),
                ),
              );
            },
            icon: const Icon(Icons.info_outline),
            label: const Text('Ver adaptación del proyecto'),
          ),
        ],
      ),
    );
  }
}
