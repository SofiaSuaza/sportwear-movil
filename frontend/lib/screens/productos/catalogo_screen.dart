import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/productos_service.dart';
import '../../services/notificaciones_service.dart';
import '../../theme/app_colors.dart';
import 'detalle_producto_screen.dart';
import '../pedidos/mis_pedidos_screen.dart';
import '../admin/admin_screen.dart';
import '../auth/login_screen.dart';
import '../perfil/perfil_screen.dart';
import '../carrito/carrito_screen.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});
  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final _productosService = ProductosService();
  final _notificacionesService = NotificacionesService();
  List<dynamic> _productos = [];
  List<dynamic> _categorias = [];
  List<dynamic> _notificaciones = [];
  String? _categoriaSeleccionada;
  String _busqueda = '';
  bool _loading = true;
  int _bottomIndex = 0;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => _loading = true);
    try {
      final cats = await _productosService.getCategorias();
      final prods = await _productosService.getProductos(
        categoriaId: _categoriaSeleccionada,
        busqueda: _busqueda.isEmpty ? null : _busqueda,
      );
      final auth = Provider.of<AuthService>(context, listen: false);
      List<dynamic> nots = [];
      if (auth.isLoggedIn)
        nots = await _notificacionesService.getMisNotificaciones();
      if (mounted)
        setState(() {
          _categorias = cats;
          _productos = prods;
          _notificaciones = nots.where((n) => n['leida'] == false).toList();
          _loading = false;
        });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onBottomTap(int i) {
    final auth = Provider.of<AuthService>(context, listen: false);
    setState(() => _bottomIndex = i);
    if (i == 1) {
      if (!auth.isLoggedIn) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      } else if (auth.esAdmin) {
        // Admin no puede acceder a "Mis pedidos"
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Los administradores no pueden acceder a esta sección',
            ),
            backgroundColor: AppColors.warning,
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MisPedidosScreen()),
        );
      }
    } else if (i == 2) {
      if (!auth.isLoggedIn) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PerfilScreen()),
        );
      }
    } else if (i == 3 && auth.esAdmin) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AdminScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.border, height: 1),
        ),
        title: Row(
          children: [
            Image.asset('assets/logo.jpeg', height: 30, width: 30),
            const SizedBox(width: 8),
            const Text(
              'Sport',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w300,
                color: AppColors.charcoal,
              ),
            ),
            const Text(
              'Wear',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.charcoal,
              ),
            ),
          ],
        ),
        actions: [
          // Carrito (solo para clientes)
          if (!auth.esAdmin)
            Consumer<CarritoProvider>(
              builder:
                  (_, carrito, __) => Stack(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.shopping_bag_outlined,
                          color: AppColors.charcoal,
                        ),
                        onPressed:
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CarritoScreen(),
                              ),
                            ),
                      ),
                      if (carrito.cantidad > 0)
                        Positioned(
                          right: 6,
                          top: 6,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: const BoxDecoration(
                              color: AppColors.charcoal,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${carrito.cantidad}',
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
            ),
          // Notificaciones
          if (auth.isLoggedIn)
            Stack(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.notifications_outlined,
                    color: AppColors.charcoal,
                  ),
                  onPressed: () => _mostrarNotificaciones(context),
                ),
                if (_notificaciones.isNotEmpty)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.danger,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          if (!auth.isLoggedIn)
            TextButton(
              onPressed:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ).then((_) => _cargarDatos()),
              child: const Text(
                'Ingresar',
                style: TextStyle(
                  color: AppColors.charcoal,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.pale,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextField(
                onChanged: (v) {
                  setState(() => _busqueda = v);
                  _cargarDatos();
                },
                style: const TextStyle(fontSize: 13, color: AppColors.charcoal),
                decoration: const InputDecoration(
                  hintText: 'Buscar producto...',
                  hintStyle: TextStyle(
                    color: AppColors.taupe,
                    fontWeight: FontWeight.w300,
                    fontSize: 13,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppColors.taupe,
                    size: 18,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),
          Container(
            color: AppColors.white,
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categorias.length + 1,
              itemBuilder: (_, i) {
                if (i == 0)
                  return _chip('Todos', _categoriaSeleccionada == null, () {
                    setState(() => _categoriaSeleccionada = null);
                    _cargarDatos();
                  });
                final cat = _categorias[i - 1];
                return _chip(
                  cat['nombre'],
                  _categoriaSeleccionada == cat['id'].toString(),
                  () {
                    setState(
                      () => _categoriaSeleccionada = cat['id'].toString(),
                    );
                    _cargarDatos();
                  },
                );
              },
            ),
          ),
          Container(height: 1, color: AppColors.border),
          Expanded(
            child:
                _loading
                    ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.taupe,
                        strokeWidth: 1.5,
                      ),
                    )
                    : _productos.isEmpty
                    ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 48,
                            color: AppColors.light,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No hay productos disponibles',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    )
                    : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.62,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                      itemCount: _productos.length,
                      itemBuilder:
                          (_, i) => _TarjetaProducto(producto: _productos[i]),
                    ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _bottomIndex,
          backgroundColor: AppColors.white,
          selectedItemColor: AppColors.charcoal,
          unselectedItemColor: AppColors.muted,
          selectedLabelStyle: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Inicio',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag_outlined),
              activeIcon: Icon(Icons.shopping_bag),
              label: 'Pedidos',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Perfil',
            ),
            if (auth.esAdmin)
              const BottomNavigationBarItem(
                icon: Icon(Icons.admin_panel_settings_outlined),
                activeIcon: Icon(Icons.admin_panel_settings),
                label: 'Admin',
              ),
          ],
          onTap: _onBottomTap,
        ),
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8, top: 6, bottom: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: selected ? AppColors.charcoal : Colors.transparent,
            border: Border.all(
              color: selected ? AppColors.charcoal : AppColors.border,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
                color: selected ? AppColors.white : AppColors.charcoal,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _mostrarNotificaciones(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder:
          (_) => Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Notificaciones',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.charcoal,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child:
                    _notificaciones.isEmpty
                        ? const Center(
                          child: Text(
                            'Sin notificaciones',
                            style: TextStyle(color: AppColors.muted),
                          ),
                        )
                        : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _notificaciones.length,
                          separatorBuilder:
                              (_, __) => const Divider(color: AppColors.border),
                          itemBuilder: (_, i) {
                            final n = _notificaciones[i];
                            return ListTile(
                              leading: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.pale,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.notifications_outlined,
                                  color: AppColors.taupe,
                                  size: 18,
                                ),
                              ),
                              title: Text(
                                n['titulo'] ?? '',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.charcoal,
                                ),
                              ),
                              subtitle: Text(
                                n['mensaje'] ?? '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                              onTap: () async {
                                await _notificacionesService.marcarLeida(
                                  n['id'],
                                );
                                _cargarDatos();
                                Navigator.pop(context);
                              },
                            );
                          },
                        ),
              ),
            ],
          ),
    );
  }
}

class _TarjetaProducto extends StatefulWidget {
  final dynamic producto;
  const _TarjetaProducto({required this.producto});
  @override
  State<_TarjetaProducto> createState() => _TarjetaProductoState();
}

class _TarjetaProductoState extends State<_TarjetaProducto> {
  final ProductosService _service = ProductosService();
  List<dynamic> _imagenes = [];
  List<dynamic> _variantes = [];
  int _imgIdx = 0;

  @override
  void initState() {
    super.initState();
    _cargarDetalle();
  }

  Future<void> _cargarDetalle() async {
    try {
      final detalle = await _service.getProductoById(widget.producto['id']);
      if (mounted)
        setState(() {
          _imagenes = List<dynamic>.from(detalle['imagenes'] ?? []);
          _variantes = List<dynamic>.from(detalle['inventario'] ?? []);
        });
    } catch (_) {}
  }

  List<Map<String, String>> get _coloresUnicos {
    final Map<String, String> mapa = {};
    for (final v in _variantes) {
      final color = v['color']?.toString() ?? '';
      final hex = v['codigo_hex']?.toString() ?? '#888888';
      if (color.isNotEmpty) mapa[color] = hex;
    }
    return mapa.entries.map((e) => {'color': e.key, 'hex': e.value}).toList();
  }

  Color _hexColor(String hex) {
    try {
      return Color(int.parse(hex.replaceAll('#', '0xFF')));
    } catch (_) {
      return AppColors.muted;
    }
  }

  String _fmt(dynamic precio) {
    if (precio == null) return '\$0';
    final n = double.tryParse(precio.toString()) ?? 0;
    return '\$${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.producto;
    final agotado =
        (p['stock_total'] == null || p['stock_total'].toString() == '0');
    final stockBajo =
        !agotado && (double.tryParse(p['stock_total'].toString()) ?? 0) < 5;
    final imgs =
        _imagenes.isNotEmpty
            ? _imagenes
            : (p['imagen_principal'] != null
                ? [
                  {'url': p['imagen_principal']},
                ]
                : <dynamic>[]);

    return GestureDetector(
      onTap:
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetalleProductoScreen(productoId: p['id']),
            ),
          ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(7),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: double.infinity,
                      child:
                          imgs.isNotEmpty && _imgIdx < imgs.length
                              ? Image.network(
                                imgs[_imgIdx]['url']?.toString() ?? '',
                                fit: BoxFit.cover,
                                loadingBuilder:
                                    (_, child, progress) =>
                                        progress == null
                                            ? child
                                            : Container(
                                              color: AppColors.pale,
                                              child: const Center(
                                                child:
                                                    CircularProgressIndicator(
                                                      color: AppColors.light,
                                                      strokeWidth: 1,
                                                    ),
                                              ),
                                            ),
                                errorBuilder:
                                    (_, __, ___) => Container(
                                      color: AppColors.pale,
                                      child: Center(
                                        child: Image.asset(
                                          'assets/logo.jpeg',
                                          height: 40,
                                          opacity: const AlwaysStoppedAnimation(
                                            0.3,
                                          ),
                                        ),
                                      ),
                                    ),
                              )
                              : Container(
                                color: AppColors.pale,
                                child: Center(
                                  child: Image.asset(
                                    'assets/logo.jpeg',
                                    height: 40,
                                    opacity: const AlwaysStoppedAnimation(0.3),
                                  ),
                                ),
                              ),
                    ),
                  ),
                  if (imgs.length > 1) ...[
                    Positioned(
                      left: 4,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: GestureDetector(
                          onTap: () {
                            if (mounted)
                              setState(
                                () =>
                                    _imgIdx =
                                        (_imgIdx - 1 + imgs.length) %
                                        imgs.length,
                              );
                          },
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.chevron_left,
                              size: 14,
                              color: AppColors.charcoal,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 4,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: GestureDetector(
                          onTap: () {
                            if (mounted)
                              setState(
                                () => _imgIdx = (_imgIdx + 1) % imgs.length,
                              );
                          },
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.chevron_right,
                              size: 14,
                              color: AppColors.charcoal,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 6,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          imgs.length,
                          (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 1.5),
                            width: i == _imgIdx ? 12 : 4,
                            height: 4,
                            decoration: BoxDecoration(
                              color:
                                  i == _imgIdx
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (agotado)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        color: AppColors.pale,
                        child: const Text(
                          'AGOTADO',
                          style: TextStyle(
                            fontSize: 7,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ),
                  if (stockBajo)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        color: AppColors.warning,
                        child: const Text(
                          'POCAS UNIDADES',
                          style: TextStyle(
                            fontSize: 7,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p['categoria']?.toString() ?? '',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 1,
                        color: AppColors.taupe,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      p['nombre']?.toString() ?? '',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.charcoal,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    if (_coloresUnicos.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children:
                              _coloresUnicos
                                  .take(5)
                                  .map(
                                    (c) => Container(
                                      margin: const EdgeInsets.only(right: 4),
                                      width: 13,
                                      height: 13,
                                      decoration: BoxDecoration(
                                        color: _hexColor(c['hex']!),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.border,
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                        ),
                      ),
                    const Divider(color: AppColors.border, height: 1),
                    const SizedBox(height: 6),
                    Text(
                      _fmt(p['precio']),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.charcoal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
