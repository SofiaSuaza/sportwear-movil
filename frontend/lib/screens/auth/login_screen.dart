import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import 'registro_screen.dart';
import 'recuperar_contrasena_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String _error = '';

  Future<void> _login() async {
    if (_emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = 'Completa todos los campos.');
      return;
    }
    setState(() { _loading = true; _error = ''; });
    final auth   = Provider.of<AuthService>(context, listen: false);
    final result = await auth.login(_emailCtrl.text.trim(), _passCtrl.text);
    setState(() => _loading = false);
    if (result['token'] == null && mounted) {
      setState(() => _error = result['mensaje'] ?? 'Credenciales incorrectas');
    } else if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 32),
              // Logo
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.white, border: Border.all(color: AppColors.border, width: 1.5)),
                child: Center(child: Image.asset('assets/logo.jpeg', width: 60, height: 60)),
              ),
              const SizedBox(height: 16),
              RichText(text: const TextSpan(children: [
                TextSpan(text: 'SPORT', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w300, letterSpacing: 4, color: AppColors.charcoal)),
                TextSpan(text: 'WEAR', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 4, color: AppColors.taupe)),
              ])),
              const SizedBox(height: 4),
              const Text('Ropa deportiva femenina', style: TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w300)),
              const SizedBox(height: 40),
              // Card
              Container(
                decoration: BoxDecoration(color: AppColors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: AppColors.taupe.withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, 4))]),
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text('BIENVENIDO', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 4, color: AppColors.taupe)),
                      const SizedBox(width: 8),
                      Expanded(child: Divider(color: AppColors.border)),
                    ]),
                    const SizedBox(height: 8),
                    const Text('Iniciar sesión', style: TextStyle(fontSize: 22, color: AppColors.charcoal, fontWeight: FontWeight.w400)),
                    const SizedBox(height: 4),
                    const Text('Accede a tu cuenta', style: TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w300)),
                    const SizedBox(height: 24),
                    _campo(_emailCtrl, 'CORREO ELECTRÓNICO', 'correo@gmail.com', Icons.mail_outline, tipo: TextInputType.emailAddress),
                    const SizedBox(height: 14),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('CONTRASEÑA', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 3, color: AppColors.muted)),
                      const SizedBox(height: 7),
                      TextField(
                        controller: _passCtrl,
                        obscureText: _obscure,
                        style: const TextStyle(fontSize: 13, color: AppColors.charcoal),
                        decoration: InputDecoration(
                          hintText: '••••••••',
                          hintStyle: const TextStyle(color: AppColors.light),
                          prefixIcon: const Icon(Icons.lock_outline, size: 16, color: AppColors.taupe),
                          suffixIcon: IconButton(
                            icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18, color: AppColors.taupe),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                          filled: true, fillColor: AppColors.pale,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.taupe)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        ),
                      ),
                    ]),
                    if (_error.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppColors.danger.withValues(alpha: 0.05), border: Border.all(color: AppColors.danger.withValues(alpha: 0.2)), borderRadius: BorderRadius.circular(8)),
                        child: Text(_error, style: const TextStyle(fontSize: 12, color: AppColors.danger)),
                      ),
                    ],
                    GestureDetector(
  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RecuperarContrasenaScreen())),
  child: const Text('¿Olvidaste tu contraseña?', style: TextStyle(fontSize: 12, color: AppColors.muted)),
),
const SizedBox(height: 6),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegistroScreen())),
                      child: const Text('¿No tienes cuenta? Regístrate', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity, height: 48,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _login,
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.charcoal, foregroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), elevation: 0),
                        child: _loading
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('INGRESAR →', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 2)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('Dvna · Sportwear', style: TextStyle(fontSize: 9, letterSpacing: 3, color: AppColors.light)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _campo(TextEditingController ctrl, String label, String hint, IconData icon, {TextInputType tipo = TextInputType.text}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 3, color: AppColors.muted)),
      const SizedBox(height: 7),
      TextField(
        controller: ctrl, keyboardType: tipo,
        style: const TextStyle(fontSize: 13, color: AppColors.charcoal),
        decoration: InputDecoration(
          hintText: hint, hintStyle: const TextStyle(color: AppColors.light),
          prefixIcon: Icon(icon, size: 16, color: AppColors.taupe),
          filled: true, fillColor: AppColors.pale,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.taupe)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    ]);
  }
}