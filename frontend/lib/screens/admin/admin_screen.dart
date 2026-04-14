import 'package:flutter/material.dart';
import '../../services/pedidos_service.dart';
import '../../theme/app_colors.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _pedidosService = PedidosService();
  List<dynamic> _pedidos = [];
  bool _loading = true;
  String _filtroEstado = 'Todos';

  final List<String> _estados = ['Todos', 'Pendiente', 'En preparación', 'Enviado', 'Entregado', 'Cancelado'];

  @override
  void initState() { super.initState(); _cargar(); }

  Future<void> _cargar() async {
    final p = await _pedidosService.getTodosPedidos();
    if (mounted) setState(() { _pedidos = p; _loading = false; });
  }

  List<dynamic> get _pedidosFiltrados => _filtroEstado == 'Todos' ? _pedidos : _pedidos.where((p) => p['estado'] == _filtroEstado).toList();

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

  String _fmt(dynamic precio) {
    if (precio == null) return '\$0';
    final n = double.tryParse(precio.toString()) ?? 0;
    return '\$${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  Future<void> _cambiarEstado(int id, String actual) async {
    final estados = ['Pendiente', 'En preparación', 'Enviado', 'Entregado', 'Cancelado'];
    final sel = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Cambiar estado', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.charcoal)),
            IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => Navigator.pop(context)),
          ]),
        ),
        ...estados.map((e) => ListTile(
          leading: Container(width: 10, height: 10, decoration: BoxDecoration(color: _colorEstado(e), shape: BoxShape.circle)),
          title: Text(e, style: TextStyle(fontSize: 14, color: AppColors.charcoal, fontWeight: e == actual ? FontWeight.w600 : FontWeight.w400)),
          trailing: e == actual ? const Icon(Icons.check, color: AppColors.taupe, size: 16) : null,
          onTap: () => Navigator.pop(context, e),
        )),
        const SizedBox(height: 16),
      ]),
    );
    if (sel != null && sel != actual) {
      await _pedidosService.actualizarEstado(id, sel);
      _cargar();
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
        title: const Text('PANEL ADMIN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 3, color: AppColors.charcoal)),
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: AppColors.charcoal, size: 20), onPressed: _cargar),
        ],
      ),
      body: Column(children: [
        // Stats rápidas
        Container(
          color: AppColors.white,
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            _stat('Total', '${_pedidos.length}', AppColors.charcoal),
            const SizedBox(width: 8),
            _stat('Pendientes', '${_pedidos.where((p) => p['estado'] == 'Pendiente').length}', AppColors.warning),
            const SizedBox(width: 8),
            _stat('Enviados', '${_pedidos.where((p) => p['estado'] == 'Enviado').length}', Colors.purple),
            const SizedBox(width: 8),
            _stat('Entregados', '${_pedidos.where((p) => p['estado'] == 'Entregado').length}', AppColors.success),
          ]),
        ),
        // Filtro por estado
        Container(
          color: AppColors.white,
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _estados.length,
            itemBuilder: (_, i) {
              final e = _estados[i];
              final sel = _filtroEstado == e;
              return Padding(
                padding: const EdgeInsets.only(right: 8, top: 6, bottom: 6),
                child: GestureDetector(
                  onTap: () => setState(() => _filtroEstado = e),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.charcoal : Colors.transparent,
                      border: Border.all(color: sel ? AppColors.charcoal : AppColors.border),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(child: Text(e, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: sel ? AppColors.white : AppColors.charcoal))),
                  ),
                ),
              );
            },
          ),
        ),
        Container(height: 1, color: AppColors.border),
        // Lista pedidos
        Expanded(
          child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.taupe, strokeWidth: 1.5))
            : _pedidosFiltrados.isEmpty
              ? const Center(child: Text('No hay pedidos', style: TextStyle(color: AppColors.muted)))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _pedidosFiltrados.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final p = _pedidosFiltrados[i];
                    final estado = p['estado'] ?? 'Pendiente';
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
                            child: Text(estado, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: _colorEstado(estado))),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        const Divider(color: AppColors.border, height: 1),
                        const SizedBox(height: 12),
                        Row(children: [
                          Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(color: AppColors.charcoal, borderRadius: BorderRadius.circular(10)),
                            child: Center(child: Text((p['cliente'] ?? 'C')[0].toUpperCase(),
                              style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w500, fontSize: 14))),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(p['cliente'] ?? '', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.charcoal)),
                            Text(p['email'] ?? '', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                          ])),
                        ]),
                        const SizedBox(height: 12),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Text('Total', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                            Text(_fmt(p['total']), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.charcoal)),
                          ]),
                          Text(p['creado_en']?.toString().substring(0, 10) ?? '', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                        ]),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => _cambiarEstado(p['id'], estado),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.charcoal,
                              side: const BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                            child: const Text('CAMBIAR ESTADO', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 2)),
                          ),
                        ),
                      ]),
                    );
                  },
                ),
        ),
      ]),
    );
  }

  Widget _stat(String label, String valor, Color color) {
    return Expanded(child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withValues(alpha: 0.2))),
      child: Column(children: [
        Text(valor, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: color)),
        Text(label, style: TextStyle(fontSize: 9, color: color, letterSpacing: 0.5), textAlign: TextAlign.center),
      ]),
    ));
  }
}