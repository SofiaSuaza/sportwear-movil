import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../theme/app_colors.dart';

class RecuperarContrasenaScreen extends StatefulWidget {
  const RecuperarContrasenaScreen({super.key});
  @override
  State<RecuperarContrasenaScreen> createState() => _RecuperarContrasenaScreenState();
}

class _RecuperarContrasenaScreenState extends State<RecuperarContrasenaScreen> {
  final _emailCtrl = TextEditingController();
  bool _loading  = false;
  bool _enviado  = false;
  String _error  = '';

  Future<void> _recuperar() async {
    if (_emailCtrl.text.isEmpty) {
      setState(() => _error = 'Ingresa tu correo electrónico');
      return;
    }
    setState(() { _loading = true; _error = ''; });
    try {
      await http.post(
        Uri.parse('http://localhost:3000/api/auth/recuperar'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': _emailCtrl.text.trim()}),
      );
      if (mounted) setState(() { _enviado = true; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _loading = false; _enviado = true; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.white, elevation: 0,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(color: AppColors.border, height: 1)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.charcoal, size: 20), onPressed: () => Navigator.pop(context)),
        title: RichText(text: const TextSpan(children: [
          TextSpan(text: 'SPORT', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w300, letterSpacing: 3, color: AppColors.charcoal)),
          TextSpan(text: 'WEAR', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 3, color: AppColors.taupe)),
        ])),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _enviado ? _pantallaExito() : _formulario(),
      ),
    );
  }

  Widget _formulario() {
    return Container(
      decoration: BoxDecoration(color: AppColors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: AppColors.taupe.withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, 4))]),
      padding: const EdgeInsets.all(28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          const Text('RECUPERAR ACCESO', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 4, color: AppColors.taupe)),
          const SizedBox(width: 8),
          Expanded(child: Divider(color: AppColors.border)),
        ]),
        const SizedBox(height: 8),
        const Text('¿Olvidaste tu contraseña?', style: TextStyle(fontSize: 22, color: AppColors.charcoal, fontWeight: FontWeight.w400)),
        const SizedBox(height: 4),
        const Text('Ingresa tu correo y te enviaremos instrucciones para recuperar tu cuenta.', style: TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w300, height: 1.5)),
        const SizedBox(height: 24),
        const Text('CORREO ELECTRÓNICO', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 3, color: AppColors.muted)),
        const SizedBox(height: 7),
        TextField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          style: const TextStyle(fontSize: 13, color: AppColors.charcoal),
          decoration: InputDecoration(
            hintText: 'correo@gmail.com',
            hintStyle: const TextStyle(color: AppColors.light),
            prefixIcon: const Icon(Icons.mail_outline, size: 16, color: AppColors.taupe),
            filled: true, fillColor: AppColors.pale,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.taupe)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
        if (_error.isNotEmpty) ...[
          const SizedBox(height: 12),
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
            onPressed: _loading ? null : _recuperar,
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.charcoal, foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), elevation: 0),
            child: _loading
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text('ENVIAR INSTRUCCIONES →', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 2)),
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Center(child: Text('← Volver al inicio de sesión', style: TextStyle(fontSize: 12, color: AppColors.muted))),
        ),
      ]),
    );
  }

  Widget _pantallaExito() {
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: 80, height: 80,
        decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.1), shape: BoxShape.circle),
        child: const Icon(Icons.mark_email_read_outlined, color: AppColors.success, size: 40),
      ),
      const SizedBox(height: 24),
      const Text('¡Correo enviado!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: AppColors.charcoal)),
      const SizedBox(height: 8),
      Text('Si el correo ${_emailCtrl.text} está registrado, recibirás instrucciones para recuperar tu contraseña.',
        textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.muted, height: 1.5)),
      const SizedBox(height: 32),
      SizedBox(
        width: double.infinity, height: 48,
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.charcoal, foregroundColor: AppColors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), elevation: 0),
          child: const Text('VOLVER AL LOGIN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 2)),
        ),
      ),
    ]);
  }
}