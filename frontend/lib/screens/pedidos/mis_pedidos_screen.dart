import 'package:flutter/material.dart';
import '../../services/pedidos_service.dart';
import '../../theme/app_colors.dart';

class MisPedidosScreen extends StatefulWidget {
  const MisPedidosScreen({super.key});
  @override
  State<MisPedidosScreen> createState() => _MisPedidosScreenState();
}

class _MisPedidosScreenState extends State<MisPedidosScreen> {
  final _pedidosService = PedidosService();
  List<dynamic> _pedidos = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _cargar(); }

  Future<void> _cargar() async {
    final p = await _pedidosService.getMisPedidos();
    if (mounted) setState(() { _pedidos = p; _loading = false; });
  }

  Color _colorEstado(String e) {
    switch (e) {
      case 'Pendiente':      return AppColors.warning;
      case 'En preparación': return Colors.blue;
      case 'Enviado':        return Colors.purple;
      case 'Entregado':      return AppColors.success;
      case 'Cancelado':      return AppColors.danger;
      default:               return AppColors.muted;
    }
  }

  IconData _iconoEstado(String e) {
    switch (e) {
      case 'Pendiente':      return Icons.schedule;
      case 'En preparación': return Icons.inventory_2_outlined;
      case 'Enviado':        return Icons.local_shipping_outlined;
      case 'Entregado':      return Icons.check_circle_outline;
      case 'Cancelado':      return Icons.cancel_outlined;
      default:               return Icons.help_outline;
    }
  }

  String _fmt(dynamic precio) {
    if (precio == null) return '\$0';
    final n = double.tryParse(precio.toString()) ?? 0;
    return '\$${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.white, elevation: 0,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(color: AppColors.border, height: 1)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.charcoal, size: 20), onPressed: () => Navigator.pop(context)),
        title: const Text('MIS PEDIDOS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 3, color: AppColors.charcoal)),
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator(color: AppColors.taupe, strokeWidth: 1.5))
        : _pedidos.isEmpty
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.shopping_bag_outlined, size: 64, color: AppColors.light),
              const SizedBox(height: 16),
              const Text('No tienes pedidos aún', style: TextStyle(fontSize: 16, color: AppColors.muted)),
              const SizedBox(height: 8),
              const Text('Explora el catálogo y haz tu primera compra', style: TextStyle(fontSize: 13, color: AppColors.light)),
            ]))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _pedidos.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final p = _pedidos[i];
                final estado = p['estado'] ?? 'Pendiente';
                final items = p['items'] as List? ?? [];
                return Container(
                  decoration: BoxDecoration(color: AppColors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('Pedido #${p['id']}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.charcoal)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _colorEstado(estado).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _colorEstado(estado).withValues(alpha: 0.3)),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(_iconoEstado(estado), size: 12, color: _colorEstado(estado)),
                          const SizedBox(width: 4),
                          Text(estado, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: _colorEstado(estado))),
                        ]),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    const Divider(color: AppColors.border, height: 1),
                    const SizedBox(height: 12),
                    if (items.isNotEmpty) ...items.take(2).map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(children: [
                        Container(width: 4, height: 4, decoration: const BoxDecoration(color: AppColors.taupe, shape: BoxShape.circle)),
                        const SizedBox(width: 8),
                        Expanded(child: Text('${item['producto']} — ${item['talla']} / ${item['color']}',
                          style: const TextStyle(fontSize: 12, color: AppColors.charcoal), maxLines: 1, overflow: TextOverflow.ellipsis)),
                        Text('x${item['cantidad']}', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                      ]),
                    )),
                    if (items.length > 2) Text('+${items.length - 2} productos más', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                    const SizedBox(height: 12),
                    const Divider(color: AppColors.border, height: 1),
                    const SizedBox(height: 12),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Total', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                        Text(_fmt(p['total']), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.charcoal)),
                      ]),
                      Text(p['creado_en']?.toString().substring(0, 10) ?? '', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                    ]),
                  ]),
                );
              },
            ),
    );
  }
}