import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../theme/app_colors.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});
  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _idCtrl        = TextEditingController();
  final _nombreCtrl    = TextEditingController();
  final _apellidoCtrl  = TextEditingController();
  final _emailCtrl     = TextEditingController();
  final _telefonoCtrl  = TextEditingController();
  final _direccionCtrl = TextEditingController();
  final _passCtrl      = TextEditingController();
  bool _loading = false;
  String _error = '';

  Future<void> _registro() async {
    if (_idCtrl.text.isEmpty || _nombreCtrl.text.isEmpty || _emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = 'Completa los campos obligatorios');
      return;
    }
    setState(() { _loading = true; _error = ''; });
    try {
      final response = await http.post(
        Uri.parse('http://localhost:3000/api/auth/registro'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'identificacion': _idCtrl.text, 'nombre': _nombreCtrl.text,
          'apellido': _apellidoCtrl.text, 'email': _emailCtrl.text,
          'telefono': _telefonoCtrl.text, 'direccion': _direccionCtrl.text,
          'contrasena': _passCtrl.text,
        }),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 201 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('¡Cuenta creada! Inicia sesión'), backgroundColor: AppColors.success));
        Navigator.pop(context);
      } else {
        setState(() => _error = data['mensaje'] ?? 'Error al registrar');
      }
    } catch (e) {
      setState(() => _error = 'Error de conexión');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(color: AppColors.border, height: 1)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.charcoal, size: 20), onPressed: () => Navigator.pop(context)),
        title: RichText(text: const TextSpan(children: [
          TextSpan(text: 'SPORT', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w300, letterSpacing: 3, color: AppColors.charcoal)),
          TextSpan(text: 'WEAR', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 3, color: AppColors.taupe)),
        ])),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(color: AppColors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Text('NUEVA CUENTA', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 4, color: AppColors.taupe)),
              const SizedBox(width: 8),
              Expanded(child: Divider(color: AppColors.border)),
            ]),
            const SizedBox(height: 8),
            const Text('Regístrate', style: TextStyle(fontSize: 22, color: AppColors.charcoal, fontWeight: FontWeight.w400)),
            const SizedBox(height: 24),
            _campo(_idCtrl, 'IDENTIFICACIÓN *', Icons.badge_outlined),
            _campo(_nombreCtrl, 'NOMBRE *', Icons.person_outlined),
            _campo(_apellidoCtrl, 'APELLIDO', Icons.person_outlined),
            _campo(_emailCtrl, 'CORREO ELECTRÓNICO *', Icons.mail_outline, tipo: TextInputType.emailAddress),
            _campo(_telefonoCtrl, 'TELÉFONO', Icons.phone_outlined, tipo: TextInputType.phone),
            _campo(_direccionCtrl, 'DIRECCIÓN', Icons.location_on_outlined),
            _campo(_passCtrl, 'CONTRASEÑA *', Icons.lock_outline, obscure: true),
            if (_error.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.danger.withValues(alpha: 0.05), border: Border.all(color: AppColors.danger.withValues(alpha: 0.2)), borderRadius: BorderRadius.circular(8)),
                child: Text(_error, style: const TextStyle(fontSize: 12, color: AppColors.danger)),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity, height: 48,
              child: ElevatedButton(
                onPressed: _loading ? null : _registro,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.charcoal, foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), elevation: 0),
                child: _loading
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('CREAR CUENTA →', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 2)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _campo(TextEditingController ctrl, String label, IconData icon, {TextInputType tipo = TextInputType.text, bool obscure = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 3, color: AppColors.muted)),
        const SizedBox(height: 7),
        TextField(
          controller: ctrl, keyboardType: tipo, obscureText: obscure,
          style: const TextStyle(fontSize: 13, color: AppColors.charcoal),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 16, color: AppColors.taupe),
            filled: true, fillColor: AppColors.pale,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.taupe)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ]),
    );
  }
}