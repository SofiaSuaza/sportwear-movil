import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../auth/login_screen.dart';
import '../pedidos/mis_pedidos_screen.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});
  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  Map<String, dynamic>? _datosCompletos;
  bool _loading = true;

  @override
  void initState() { super.initState(); _cargarPerfil(); }

  Future<void> _cargarPerfil() async {
    final auth = Provider.of<AuthService>(context, listen: false);
    final datos = await auth.getPerfil();
    if (mounted) setState(() { _datosCompletos = datos; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final auth    = Provider.of<AuthService>(context);
    final usuario = auth.usuario;
    final esAdmin = usuario?['rol'] == 'admin';

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.white, elevation: 0,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(color: AppColors.border, height: 1)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.charcoal, size: 20), onPressed: () => Navigator.pop(context)),
        title: Text(esAdmin ? 'MI CUENTA' : 'MI PERFIL', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 3, color: AppColors.charcoal)),
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator(color: AppColors.taupe, strokeWidth: 1.5))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              const SizedBox(height: 16),
              Container(
                width: 80, height: 80,
                decoration: const BoxDecoration(color: AppColors.charcoal, shape: BoxShape.circle),
                child: Center(child: Text(
                  ((_datosCompletos?['nombre'] ?? usuario?['nombre'] ?? 'U') as String)[0].toUpperCase(),
                  style: const TextStyle(color: AppColors.white, fontSize: 32, fontWeight: FontWeight.w300),
                )),
              ),
              const SizedBox(height: 12),
              Text(
                '${_datosCompletos?['nombre'] ?? ''} ${_datosCompletos?['apellido'] ?? ''}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w400, color: AppColors.charcoal),
              ),
              const SizedBox(height: 4),
              Text(_datosCompletos?['email'] ?? '', style: const TextStyle(fontSize: 13, color: AppColors.muted)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: AppColors.pale, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
                child: Text(
                  esAdmin ? 'ADMINISTRADOR' : 'CLIENTE',
                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 2, color: AppColors.taupe),
                ),
              ),
              const SizedBox(height: 28),
              // Info personal
              Container(
                decoration: BoxDecoration(color: AppColors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Text('INFORMACIÓN PERSONAL', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 3, color: AppColors.muted)),
                    const SizedBox(width: 8),
                    Expanded(child: Divider(color: AppColors.border)),
                  ]),
                  const SizedBox(height: 16),
                  _infoRow(Icons.badge_outlined, 'Identificación', _datosCompletos?['identificacion']?.toString() ?? '—'),
                  _infoRow(Icons.mail_outline, 'Correo', _datosCompletos?['email']?.toString() ?? '—'),
                  _infoRow(Icons.phone_outlined, 'Teléfono', _datosCompletos?['telefono']?.toString() ?? '—'),
                  _infoRow(Icons.location_on_outlined, 'Dirección', _datosCompletos?['direccion']?.toString() ?? '—'),
                ]),
              ),
              const SizedBox(height: 12),
              // Solo cliente ve mis pedidos
              if (!esAdmin) ...[
                _opcion(context, Icons.shopping_bag_outlined, 'Mis pedidos', 'Ver historial de compras',
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MisPedidosScreen()))),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity, height: 48,
                child: OutlinedButton(
                  onPressed: () async {
                    await auth.logout();
                    if (context.mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('CERRAR SESIÓN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 2)),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Dvna · Sportwear', style: TextStyle(fontSize: 9, letterSpacing: 3, color: AppColors.light)),
            ]),
          ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(children: [
        Icon(icon, size: 16, color: AppColors.taupe),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.muted, letterSpacing: 1)),
          Text(value, style: const TextStyle(fontSize: 13, color: AppColors.charcoal, fontWeight: FontWeight.w400)),
        ])),
      ]),
    );
  }

  Widget _opcion(BuildContext context, IconData icon, String titulo, String subtitulo, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(color: AppColors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: AppColors.pale, borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, size: 18, color: AppColors.charcoal)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titulo, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.charcoal)),
            Text(subtitulo, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ])),
          const Icon(Icons.chevron_right, color: AppColors.light, size: 20),
        ]),
      ),
    );
  }
}