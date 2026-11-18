import 'package:flutter/material.dart';

import '../models/profile.dart';
import '../services/api_exception.dart';
import '../services/cognito_auth.dart';
import '../services/profile_service.dart';

// cuenta cognito
class CognitoAccountScreen extends StatefulWidget {
  const CognitoAccountScreen({super.key});

  @override
  State<CognitoAccountScreen> createState() => _CognitoAccountScreenState();
}

class _CognitoAccountScreenState extends State<CognitoAccountScreen> {
  final _profiles = ProfileService();

  MyProfile? _profile;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // cargar perfil
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final profile = await _profiles.get();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  // cambiar nombre
  Future<void> _editName() async {
    final current = _profile?.displayName ?? CognitoAuth.instance.displayName;
    final controller = TextEditingController(text: current);

    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFF4EFE6),
        title: const Text('Cambiar nombre'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 50,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nombre'),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    controller.dispose();

    // sin cambios
    final name = newName?.trim();
    if (name == null || name == current) return;
    if (name.isEmpty) {
      _showMessage('El nombre no puede estar vacío.');
      return;
    }

    try {
      final profile = await _profiles.updateDisplayName(name);
      if (!mounted) return;
      setState(() => _profile = profile);
      _showMessage('Nombre actualizado.');
    } on ApiException catch (e) {
      _showMessage(e.message);
    }
  }

  // cerrar sesion
  Future<void> _logout() async {
    await CognitoAuth.instance.logout();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  // aviso abajo
  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = CognitoAuth.instance;
    final name = _profile?.displayName ?? auth.displayName;
    final email = _profile?.email ?? auth.email;
    final since = _profile?.createdAt.toLocal();

    return Scaffold(
      // barra arriba
      appBar: AppBar(
        title: const Text(
          'Mi cuenta',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E1E1E),
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // icono perfil
              const Align(
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Color(0xFFD9D2C5),
                  child: Icon(
                    Icons.person,
                    size: 70,
                    color: Color(0xFF1E1E1E),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // nombre con lapiz
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        color: Color(0xFF1E1E1E),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _loading ? null : _editName,
                    icon: const Icon(Icons.edit, size: 20),
                    tooltip: 'Cambiar nombre',
                  ),
                ],
              ),

              // correo
              Text(
                email,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF7A746B)),
              ),

              // fecha de alta
              if (since != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Miembro desde ${since.day}/${since.month}/${since.year}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF7A746B),
                    ),
                  ),
                ),

              // cargando
              if (_loading)
                const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),

              // error
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Column(
                    children: [
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                      TextButton(
                        onPressed: _load,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 32),

              // boton cerrar sesion
              OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: const Text('Cerrar sesión'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
