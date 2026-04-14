import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/productos_service.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../carrito/carrito_screen.dart';

class DetalleProductoScreen extends StatefulWidget {
  final int productoId;
  const DetalleProductoScreen({super.key, required this.productoId});
  @override
  State<DetalleProductoScreen> createState() => _DetalleProductoScreenState();
}

class _DetalleProductoScreenState extends State<DetalleProductoScreen> {
  final _productosService = ProductosService();
  Map<String, dynamic>? _producto;
  List<dynamic> _imagenes = [];
  List<dynamic> _variantes = [];
  String? _talla;
  String? _color;
  int _cantidad = 1;
  int _imgActiva = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final p = await _productosService.getProductoById(widget.productoId);
    if (mounted)
      setState(() {
        _producto = p;
        _imagenes = List<dynamic>.from(p['imagenes'] ?? []);
        _variantes = List<dynamic>.from(p['inventario'] ?? []);
        _loading = false;
      });
  }

  String _fmt(dynamic precio) {
    if (precio == null) return '\$0';
    final n = double.tryParse(precio.toString()) ?? 0;
    return '\$${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  Color _hexColor(String hex) {
    try {
      return Color(int.parse(hex.replaceAll('#', '0xFF')));
    } catch (_) {
      return AppColors.muted;
    }
  }

  List<String> get _tallasUnicas =>
      _variantes
          .map((v) => v['talla']?.toString() ?? '')
          .toSet()
          .where((t) => t.isNotEmpty)
          .toList();

  List<Map<String, String>> get _coloresDetalTalla {
    final Map<String, String> mapa = {};
    for (final v in _variantes.where(
      (v) => _talla == null || v['talla'] == _talla,
    )) {
      final color = v['color']?.toString() ?? '';
      final hex = v['codigo_hex']?.toString() ?? '#888888';
      if (color.isNotEmpty) mapa[color] = hex;
    }
    return mapa.entries.map((e) => {'color': e.key, 'hex': e.value}).toList();
  }

  int get _stockActual {
    if (_talla == null || _color == null) return 0;
    final v =
        _variantes
            .where((v) => v['talla'] == _talla && v['color'] == _color)
            .firstOrNull;
    return v != null
        ? (double.tryParse(v['stock'].toString()) ?? 0).toInt()
        : 0;
  }

  List<dynamic> get _imagenesDelColor {
    if (_color == null || _imagenes.isEmpty) return _imagenes;
    final coloresUnicos = <String>[];
    for (final v in _variantes) {
      final c = v['color']?.toString() ?? '';
      if (c.isNotEmpty && !coloresUnicos.contains(c)) coloresUnicos.add(c);
    }
    final colorIdx = coloresUnicos.indexOf(_color!);
    if (colorIdx < 0) return _imagenes;
    final imgsPorColor = (_imagenes.length / coloresUnicos.length).ceil();
    final inicio = colorIdx * imgsPorColor;
    final fin = (inicio + imgsPorColor).clamp(0, _imagenes.length);
    if (inicio >= _imagenes.length) return _imagenes;
    return _imagenes.sublist(inicio, fin);
  }

  void _agregarAlCarrito() {
    final auth = Provider.of<AuthService>(context, listen: false);
    if (auth.esAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Los administradores no pueden agregar productos al carrito',
          ),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    if (_talla == null || _color == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona talla y color'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    final carrito = Provider.of<CarritoProvider>(context, listen: false);
    carrito.agregar(
      CarritoItem(
        productoId: widget.productoId,
        nombre: _producto?['nombre'] ?? '',
        categoria: _producto?['categoria'] ?? '',
        precio: double.tryParse(_producto?['precio'].toString() ?? '0') ?? 0,
        talla: _talla!,
        color: _color!,
        imagen: _imagenes.isNotEmpty ? _imagenes[0]['url']?.toString() : null,
        cantidad: _cantidad,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('¡Agregado al carrito!'),
        backgroundColor: AppColors.success,
        action: SnackBarAction(
          label: 'Ver carrito',
          textColor: AppColors.white,
          onPressed:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CarritoScreen()),
              ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading)
      return const Scaffold(
        backgroundColor: AppColors.cream,
        body: Center(
          child: CircularProgressIndicator(
            color: AppColors.taupe,
            strokeWidth: 1.5,
          ),
        ),
      );

    final stock = _stockActual;
    final imgs = _imagenesDelColor;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.border, height: 1),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: AppColors.charcoal,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'SPORTWEAR',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 3,
            color: AppColors.taupe,
          ),
        ),
        actions: [
          Consumer<AuthService>(
            builder: (context, auth, child) {
              if (!auth.esAdmin) {
                return Consumer<CarritoProvider>(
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
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen principal
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 3 / 4,
                  child: Container(
                    color: AppColors.pale,
                    child:
                        imgs.isNotEmpty && _imgActiva < imgs.length
                            ? Image.network(
                              imgs[_imgActiva]['url']?.toString() ?? '',
                              fit: BoxFit.cover,
                              loadingBuilder:
                                  (_, child, progress) =>
                                      progress == null
                                          ? child
                                          : Container(
                                            color: AppColors.pale,
                                            child: const Center(
                                              child: CircularProgressIndicator(
                                                color: AppColors.light,
                                                strokeWidth: 1,
                                              ),
                                            ),
                                          ),
                              errorBuilder:
                                  (_, __, ___) => Center(
                                    child: Image.asset(
                                      'assets/logo.jpeg',
                                      height: 80,
                                      opacity: const AlwaysStoppedAnimation(
                                        0.3,
                                      ),
                                    ),
                                  ),
                            )
                            : Center(
                              child: Image.asset(
                                'assets/logo.jpeg',
                                height: 80,
                                opacity: const AlwaysStoppedAnimation(0.3),
                              ),
                            ),
                  ),
                ),
                if (imgs.length > 1) ...[
                  Positioned(
                    left: 12,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: GestureDetector(
                        onTap:
                            () => setState(
                              () =>
                                  _imgActiva =
                                      (_imgActiva - 1 + imgs.length) %
                                      imgs.length,
                            ),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.chevron_left,
                            size: 20,
                            color: AppColors.charcoal,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: GestureDetector(
                        onTap:
                            () => setState(
                              () => _imgActiva = (_imgActiva + 1) % imgs.length,
                            ),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.chevron_right,
                            size: 20,
                            color: AppColors.charcoal,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 14,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        imgs.length,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          width: i == _imgActiva ? 18 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color:
                                i == _imgActiva
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            // Miniaturas
            if (imgs.length > 1)
              SizedBox(
                height: 72,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: imgs.length,
                  itemBuilder:
                      (_, i) => GestureDetector(
                        onTap: () => setState(() => _imgActiva = i),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color:
                                  i == _imgActiva
                                      ? AppColors.charcoal
                                      : AppColors.border,
                              width: i == _imgActiva ? 1.5 : 1,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: Image.network(
                              imgs[i]['url']?.toString() ?? '',
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (_, __, ___) =>
                                      Container(color: AppColors.pale),
                            ),
                          ),
                        ),
                      ),
                ),
              ),
            // Info
            Container(
              color: AppColors.white,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SPORTWEAR',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 3,
                      color: AppColors.taupe,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _producto?['nombre'] ?? '',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w400,
                      color: AppColors.charcoal,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _fmt(_producto?['precio']),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w500,
                      color: AppColors.charcoal,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 16),
                  // Tallas
                  if (_tallasUnicas.isNotEmpty) ...[
                    const Text(
                      'TALLA',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 3,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          _tallasUnicas
                              .map(
                                (t) => GestureDetector(
                                  onTap:
                                      () => setState(() {
                                        _talla = t;
                                        _color = null;
                                        _cantidad = 1;
                                        _imgActiva = 0;
                                      }),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          _talla == t
                                              ? AppColors.charcoal
                                              : Colors.transparent,
                                      border: Border.all(
                                        color:
                                            _talla == t
                                                ? AppColors.charcoal
                                                : AppColors.border,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      t,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color:
                                            _talla == t
                                                ? AppColors.white
                                                : AppColors.charcoal,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                    ),
                    const SizedBox(height: 20),
                  ],
                  // Colores
                  if (_coloresDetalTalla.isNotEmpty) ...[
                    Row(
                      children: [
                        const Text(
                          'COLOR',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 3,
                            color: AppColors.muted,
                          ),
                        ),
                        if (_color != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            _color!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.charcoal,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children:
                          _coloresDetalTalla
                              .map(
                                (c) => GestureDetector(
                                  onTap:
                                      () => setState(() {
                                        _color = c['color'];
                                        _cantidad = 1;
                                        _imgActiva = 0;
                                      }),
                                  child: Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: _hexColor(c['hex']!),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color:
                                            _color == c['color']
                                                ? AppColors.charcoal
                                                : AppColors.border,
                                        width: _color == c['color'] ? 2.5 : 1,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                    ),
                    const SizedBox(height: 20),
                  ],
                  // Stock
                  if (_talla != null && _color != null) ...[
                    Text(
                      stock == 0
                          ? 'Sin stock disponible'
                          : stock < 5
                          ? 'Solo quedan $stock unidades'
                          : 'Stock disponible: $stock unidades',
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            stock == 0
                                ? AppColors.danger
                                : stock < 5
                                ? AppColors.warning
                                : AppColors.success,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  // Cantidad
                  if (_talla != null && _color != null && stock > 0) ...[
                    const Text(
                      'CANTIDAD',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 3,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _btnCant(Icons.remove, () {
                          if (_cantidad > 1) setState(() => _cantidad--);
                        }),
                        Container(
                          width: 48,
                          alignment: Alignment.center,
                          child: Text(
                            '$_cantidad',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.charcoal,
                            ),
                          ),
                        ),
                        _btnCant(Icons.add, () {
                          if (_cantidad < stock) setState(() => _cantidad++);
                        }),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 16),
                  if (_producto?['descripcion'] != null)
                    _detalleRow(
                      'Descripción',
                      _producto!['descripcion'].toString(),
                    ),
                  _detalleRow(
                    'Categoría',
                    _producto?['categoria']?.toString() ?? '—',
                  ),
                  _detalleRow(
                    'Referencia',
                    '#${_producto?['id'].toString().padLeft(6, '0')}',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Consumer<AuthService>(
        builder: (context, auth, child) {
          if (auth.esAdmin) {
            return Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Container(
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.light,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'VISTA DE ADMINISTRADOR',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                    color: AppColors.muted,
                  ),
                ),
              ),
            );
          }
          return Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _agregarAlCarrito,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.charcoal,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'AGREGAR AL CARRITO',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _btnCant(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.pale,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(icon, size: 16, color: AppColors.charcoal),
    ),
  );

  Widget _detalleRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
              color: AppColors.muted,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.charcoal,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );
}
