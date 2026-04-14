import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../services/pedidos_service.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';

class CarritoItem {
  final int productoId;
  final String nombre;
  final String categoria;
  final double precio;
  final String talla;
  final String color;
  final String? imagen;
  int cantidad;

  CarritoItem({
    required this.productoId, required this.nombre, required this.categoria,
    required this.precio, required this.talla, required this.color,
    this.imagen, this.cantidad = 1,
  });
}

class CarritoProvider extends ChangeNotifier {
  final List<CarritoItem> _items = [];
  List<CarritoItem> get items => _items;
  double get total => _items.fold(0, (sum, i) => sum + i.precio * i.cantidad);
  int get cantidad => _items.fold(0, (sum, i) => sum + i.cantidad);

  void agregar(CarritoItem item) {
    final idx = _items.indexWhere((i) => i.productoId == item.productoId && i.talla == item.talla && i.color == item.color);
    if (idx >= 0) { _items[idx].cantidad++; } else { _items.add(item); }
    notifyListeners();
  }
  void eliminar(int idx) { _items.removeAt(idx); notifyListeners(); }
  void incrementar(int idx) { _items[idx].cantidad++; notifyListeners(); }
  void decrementar(int idx) { if (_items[idx].cantidad > 1) { _items[idx].cantidad--; notifyListeners(); } }
  void limpiar() { _items.clear(); notifyListeners(); }
}

class CarritoScreen extends StatefulWidget {
  const CarritoScreen({super.key});
  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  String _metodoPago = 'Contraentrega';
  final _direccionCtrl   = TextEditingController();
  final _numeroCtrl      = TextEditingController();
  final _nombreCtrl      = TextEditingController();
  final _vencimientoCtrl = TextEditingController();
  final _cvvCtrl         = TextEditingController();
  bool _procesando = false;
  List<CarritoItem> _itemsParaFactura = [];

  String _fmt(double p) => '\$${p.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

  String _formatCardNumber(String value) {
    value = value.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < value.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(value[i]);
    }
    return buffer.toString();
  }

  Future<void> _finalizar() async {
    final auth    = Provider.of<AuthService>(context, listen: false);
    final carrito = Provider.of<CarritoProvider>(context, listen: false);
    if (!auth.isLoggedIn) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
      return;
    }
    if (_direccionCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ingresa la dirección de entrega'), backgroundColor: AppColors.warning));
      return;
    }
    if (_metodoPago == 'Transferencia' && (_numeroCtrl.text.isEmpty || _nombreCtrl.text.isEmpty || _vencimientoCtrl.text.isEmpty || _cvvCtrl.text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Completa los datos de la tarjeta'), backgroundColor: AppColors.warning));
      return;
    }
    setState(() => _procesando = true);
    _itemsParaFactura = List.from(carrito.items);
    final totalParaFactura = carrito.total;
    final items = carrito.items.map((i) => {
      'producto_id': i.productoId, 'talla': i.talla, 'color': i.color,
      'cantidad': i.cantidad, 'metodo_pago': _metodoPago, 'direccion_entrega': _direccionCtrl.text,
    }).toList();
    final result = await PedidosService().crearPedido(items);
    setState(() => _procesando = false);
    if (result['pedido'] != null && mounted) {
      final pedido = result['pedido'];
      carrito.limpiar();
      _mostrarFactura(pedido, totalParaFactura);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['mensaje'] ?? 'Error'), backgroundColor: AppColors.danger));
    }
  }

  void _mostrarFactura(dynamic pedido, double total) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      isScrollControlled: true,
      isDismissible: false,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        maxChildSize: 0.95,
        builder: (_, ctrl) => Column(children: [
          // Header factura
          Container(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              Container(width: 48, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              Container(width: 64, height: 64,
                decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: const Icon(Icons.check_circle_outline, color: AppColors.success, size: 36)),
              const SizedBox(height: 12),
              const Text('¡Pedido confirmado!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: AppColors.charcoal)),
              const SizedBox(height: 4),
              const Text('Gracias por tu compra en DVNA SportWear', style: TextStyle(fontSize: 13, color: AppColors.muted)),
            ]),
          ),
          Expanded(child: ListView(controller: ctrl, padding: const EdgeInsets.symmetric(horizontal: 20), children: [
            // Número de pedido
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.pale, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('NÚMERO DE PEDIDO', style: TextStyle(fontSize: 9, letterSpacing: 2, color: AppColors.muted)),
                  Text('#${pedido['id'].toString().padLeft(6, '0')}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.charcoal)),
                ]),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: AppColors.warning.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.warning.withValues(alpha: 0.3))),
                  child: const Text('Pendiente', style: TextStyle(fontSize: 11, color: AppColors.warning, fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
            const SizedBox(height: 16),
            // Sección productos
            _seccionFactura('PRODUCTOS COMPRADOS'),
            ..._itemsParaFactura.map((item) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                ClipRRect(borderRadius: BorderRadius.circular(6),
                  child: Container(width: 56, height: 68, color: AppColors.pale,
                    child: item.imagen != null
                      ? Image.network(item.imagen!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image_outlined, color: AppColors.light, size: 20))
                      : const Icon(Icons.image_outlined, color: AppColors.light, size: 20))),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item.nombre, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.charcoal), maxLines: 2),
                  const SizedBox(height: 4),
                  Row(children: [
                    _chipFactura('Talla: ${item.talla}'),
                    const SizedBox(width: 4),
                    _chipFactura('Color: ${item.color}'),
                    const SizedBox(width: 4),
                    _chipFactura('x${item.cantidad}'),
                  ]),
                ])),
                Text(_fmt(item.precio * item.cantidad), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.charcoal)),
              ]),
            )),
            const SizedBox(height: 8),
            // Sección entrega
            _seccionFactura('INFORMACIÓN DE ENTREGA'),
            _filaFactura('Dirección', _direccionCtrl.text),
            _filaFactura('Método de pago', _metodoPago),
            if (_metodoPago == 'Transferencia')
              _filaFactura('Tarjeta', '•••• •••• •••• ${_numeroCtrl.text.replaceAll(' ', '').substring(_numeroCtrl.text.replaceAll(' ', '').length > 4 ? _numeroCtrl.text.replaceAll(' ', '').length - 4 : 0)}'),
            const SizedBox(height: 16),
            // Total
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.charcoal, borderRadius: BorderRadius.circular(12)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('TOTAL PAGADO', style: TextStyle(fontSize: 11, letterSpacing: 2, color: Colors.white70)),
                Text(_fmt(total), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.white)),
              ]),
            ),
            const SizedBox(height: 16),
            // Aviso notificaciones
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.pale, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
              child: Row(children: [
                const Icon(Icons.notifications_outlined, color: AppColors.taupe, size: 20),
                const SizedBox(width: 10),
                const Expanded(child: Text('Recibirás notificaciones en la app cuando el estado de tu pedido cambie.', style: TextStyle(fontSize: 12, color: AppColors.muted, height: 1.4))),
              ]),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () { Navigator.pop(context); Navigator.pop(context); },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.charcoal, foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), elevation: 0, minimumSize: const Size(double.infinity, 48)),
              child: const Text('VOLVER AL CATÁLOGO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 2)),
            ),
            const SizedBox(height: 32),
          ])),
        ]),
      ),
    );
  }

  Widget _seccionFactura(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(children: [
      Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 3, color: AppColors.muted)),
      const SizedBox(width: 8),
      Expanded(child: Divider(color: AppColors.border)),
    ]),
  );

  Widget _filaFactura(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.charcoal)),
    ]),
  );

  Widget _chipFactura(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(color: AppColors.pale, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(4)),
    child: Text(label, style: const TextStyle(fontSize: 10, color: AppColors.charcoal)),
  );

  @override
  Widget build(BuildContext context) {
    final carrito = Provider.of<CarritoProvider>(context);
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.white, elevation: 0,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(color: AppColors.border, height: 1)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.charcoal, size: 20), onPressed: () => Navigator.pop(context)),
        title: const Text('MI CARRITO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 3, color: AppColors.charcoal)),
        actions: [if (carrito.items.isNotEmpty) TextButton(onPressed: () => carrito.limpiar(),
          child: const Text('Vaciar', style: TextStyle(fontSize: 12, color: AppColors.danger)))],
      ),
      body: carrito.items.isEmpty
        ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.shopping_bag_outlined, size: 64, color: AppColors.light),
            const SizedBox(height: 16),
            const Text('Tu carrito está vacío', style: TextStyle(fontSize: 16, color: AppColors.muted)),
            const SizedBox(height: 8),
            const Text('Agrega productos desde el catálogo', style: TextStyle(fontSize: 13, color: AppColors.light)),
          ]))
        : Column(children: [
            Expanded(child: ListView(padding: const EdgeInsets.all(16), children: [
              ...carrito.items.asMap().entries.map((e) {
                final i = e.key; final item = e.value;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(color: AppColors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.all(12),
                  child: Row(children: [
                    ClipRRect(borderRadius: BorderRadius.circular(6),
                      child: Container(width: 72, height: 88, color: AppColors.pale,
                        child: item.imagen != null
                          ? Image.network(item.imagen!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image_outlined, color: AppColors.light))
                          : const Icon(Icons.image_outlined, color: AppColors.light))),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(item.categoria, style: const TextStyle(fontSize: 9, color: AppColors.taupe, letterSpacing: 1)),
                      Text(item.nombre, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.charcoal), maxLines: 2),
                      const SizedBox(height: 4),
                      Row(children: [_chip(item.talla), const SizedBox(width: 6), _chip(item.color)]),
                      const SizedBox(height: 8),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text(_fmt(item.precio * item.cantidad), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.charcoal)),
                        Row(children: [
                          _btnCant(Icons.remove, () => carrito.decrementar(i)),
                          Container(width: 28, alignment: Alignment.center, child: Text('${item.cantidad}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                          _btnCant(Icons.add, () => carrito.incrementar(i)),
                          const SizedBox(width: 6),
                          GestureDetector(onTap: () => carrito.eliminar(i), child: const Icon(Icons.close, size: 18, color: AppColors.muted)),
                        ]),
                      ]),
                    ])),
                  ]),
                );
              }),
              const SizedBox(height: 8),
              // Método de pago
              Container(
                decoration: BoxDecoration(color: AppColors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('MÉTODO DE PAGO', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 3, color: AppColors.muted)),
                  const SizedBox(height: 12),
                  _opcionPago('Contraentrega', Icons.local_shipping_outlined),
                  const SizedBox(height: 8),
                  _opcionPago('Transferencia', Icons.credit_card_outlined),
                ]),
              ),
              if (_metodoPago == 'Transferencia') ...[
                const SizedBox(height: 12),
                Container(
                  height: 180,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF2C2C2A), Color(0xFF4A4A48)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Image.asset('assets/logo.jpeg', height: 32, width: 32, color: Colors.white, colorBlendMode: BlendMode.srcIn),
                      const Text('DVNA', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 3)),
                    ]),
                    const Spacer(),
                    Text(
                      _numeroCtrl.text.isEmpty ? '•••• •••• •••• ••••' : _formatCardNumber(_numeroCtrl.text),
                      style: const TextStyle(color: Colors.white, fontSize: 18, letterSpacing: 3, fontWeight: FontWeight.w300),
                    ),
                    const SizedBox(height: 12),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('TITULAR', style: TextStyle(color: Colors.white54, fontSize: 9, letterSpacing: 2)),
                        Text(_nombreCtrl.text.isEmpty ? '— — — —' : _nombreCtrl.text.toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w400)),
                      ]),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('VENCE', style: TextStyle(color: Colors.white54, fontSize: 9, letterSpacing: 2)),
                        Text(_vencimientoCtrl.text.isEmpty ? '••/••' : _vencimientoCtrl.text,
                          style: const TextStyle(color: Colors.white, fontSize: 13)),
                      ]),
                    ]),
                  ]),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(color: AppColors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    _campoTarjeta(_numeroCtrl, 'NÚMERO DE TARJETA', '1234 5678 9012 3456',
                      tipo: TextInputType.number,
                      formato: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16)],
                      onChanged: (_) => setState(() {})),
                    const SizedBox(height: 12),
                    _campoTarjeta(_nombreCtrl, 'NOMBRE EN LA TARJETA', 'Como aparece en la tarjeta', onChanged: (_) => setState(() {})),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: _campoTarjeta(_vencimientoCtrl, 'VENCIMIENTO', 'MM/AA',
                        tipo: TextInputType.number,
                        formato: [LengthLimitingTextInputFormatter(5)],
                        onChanged: (v) {
                          if (v.length == 2 && !v.contains('/')) {
                            _vencimientoCtrl.text = '$v/';
                            _vencimientoCtrl.selection = TextSelection.fromPosition(TextPosition(offset: _vencimientoCtrl.text.length));
                          }
                          setState(() {});
                        })),
                      const SizedBox(width: 12),
                      Expanded(child: _campoTarjeta(_cvvCtrl, 'CVV', '•••',
                        tipo: TextInputType.number, obscure: true,
                        formato: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)])),
                    ]),
                  ]),
                ),
              ],
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(color: AppColors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('DIRECCIÓN DE ENTREGA', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 3, color: AppColors.muted)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _direccionCtrl,
                    style: const TextStyle(fontSize: 13, color: AppColors.charcoal),
                    decoration: InputDecoration(
                      hintText: 'Ej: Calle 10 #20-30, Medellín',
                      hintStyle: const TextStyle(color: AppColors.light, fontSize: 13),
                      prefixIcon: const Icon(Icons.location_on_outlined, size: 16, color: AppColors.taupe),
                      filled: true, fillColor: AppColors.pale,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.taupe)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 80),
            ])),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              decoration: const BoxDecoration(color: AppColors.white, border: Border(top: BorderSide(color: AppColors.border))),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('${carrito.cantidad} producto${carrito.cantidad != 1 ? 's' : ''}', style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                  Text(_fmt(carrito.total), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.charcoal)),
                ]),
                const SizedBox(height: 12),
                SizedBox(width: double.infinity, height: 48, child: ElevatedButton(
                  onPressed: _procesando ? null : _finalizar,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.charcoal, foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), elevation: 0),
                  child: _procesando
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('FINALIZAR COMPRA →', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 2)),
                )),
              ]),
            ),
          ]),
    );
  }

  Widget _chip(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: AppColors.pale, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(4)),
    child: Text(label, style: const TextStyle(fontSize: 10, color: AppColors.charcoal)),
  );

  Widget _btnCant(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(width: 28, height: 28,
      decoration: BoxDecoration(color: AppColors.pale, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(6)),
      child: Icon(icon, size: 14, color: AppColors.charcoal)),
  );

  Widget _opcionPago(String metodo, IconData icon) {
    final sel = _metodoPago == metodo;
    return GestureDetector(
      onTap: () => setState(() => _metodoPago = metodo),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: sel ? AppColors.charcoal : AppColors.pale,
          border: Border.all(color: sel ? AppColors.charcoal : AppColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(children: [
          Icon(icon, size: 18, color: sel ? AppColors.white : AppColors.charcoal),
          const SizedBox(width: 10),
          Text(metodo, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: sel ? AppColors.white : AppColors.charcoal)),
          const Spacer(),
          if (sel) const Icon(Icons.check, size: 16, color: AppColors.white),
        ]),
      ),
    );
  }

  Widget _campoTarjeta(TextEditingController ctrl, String label, String hint, {
    TextInputType tipo = TextInputType.text,
    List<TextInputFormatter> formato = const [],
    bool obscure = false,
    Function(String)? onChanged,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 3, color: AppColors.muted)),
      const SizedBox(height: 7),
      TextField(
        controller: ctrl, keyboardType: tipo, obscureText: obscure,
        inputFormatters: formato, onChanged: onChanged,
        style: const TextStyle(fontSize: 13, color: AppColors.charcoal),
        decoration: InputDecoration(
          hintText: hint, hintStyle: const TextStyle(color: AppColors.light, fontSize: 13),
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