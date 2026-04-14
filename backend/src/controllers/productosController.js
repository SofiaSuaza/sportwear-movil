const pool = require('../config/db');

const getCategorias = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT c.*, COUNT(p.id) as total_productos FROM categorias c
       LEFT JOIN productos p ON p.categoria_id = c.id AND p.activo = true
       WHERE c.activa = true GROUP BY c.id`
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al obtener categorías', error: err.message });
  }
};

const getProductos = async (req, res) => {
  const { categoria_id, precio_min, precio_max, talla, color, busqueda } = req.query;
  try {
    let query = `SELECT p.*, c.nombre as categoria,
      COALESCE(SUM(i.stock), 0) as stock_total,
      (SELECT url FROM producto_imagenes WHERE producto_id = p.id ORDER BY orden ASC LIMIT 1) as imagen_principal
      FROM productos p
      LEFT JOIN categorias c ON p.categoria_id = c.id
      LEFT JOIN inventario i ON i.producto_id = p.id
      WHERE p.activo = true`;
    const params = [];
    if (categoria_id) { params.push(categoria_id); query += ` AND p.categoria_id = $${params.length}`; }
    if (precio_min) { params.push(precio_min); query += ` AND p.precio >= $${params.length}`; }
    if (precio_max) { params.push(precio_max); query += ` AND p.precio <= $${params.length}`; }
    if (busqueda) { params.push(`%${busqueda}%`); query += ` AND p.nombre ILIKE $${params.length}`; }
    if (talla) { params.push(talla); query += ` AND i.talla = $${params.length}`; }
    if (color) { params.push(color); query += ` AND i.color = $${params.length}`; }
    query += ` GROUP BY p.id, c.nombre ORDER BY p.creado_en DESC`;
    const result = await pool.query(query, params);
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al obtener productos', error: err.message });
  }
};

const getProductoById = async (req, res) => {
  try {
    const producto = await pool.query(
      `SELECT p.*, c.nombre as categoria FROM productos p
       LEFT JOIN categorias c ON p.categoria_id = c.id WHERE p.id = $1`,
      [req.params.id]
    );
    if (producto.rows.length === 0) return res.status(404).json({ mensaje: 'Producto no encontrado' });
    const inventario = await pool.query(
      `SELECT talla, color, stock, codigo_hex FROM inventario WHERE producto_id = $1`,
      [req.params.id]
    );
    const imagenes = await pool.query(
      `SELECT url, orden FROM producto_imagenes WHERE producto_id = $1 ORDER BY orden ASC`,
      [req.params.id]
    );
    res.json({ ...producto.rows[0], inventario: inventario.rows, imagenes: imagenes.rows });
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al obtener producto', error: err.message });
  }
};

const crearProducto = async (req, res) => {
  const { nombre, descripcion, precio, imagen_url, categoria_id, inventario } = req.body;
  try {
    const result = await pool.query(
      `INSERT INTO productos (nombre, descripcion, precio, imagen_url, categoria_id)
       VALUES ($1, $2, $3, $4, $5) RETURNING *`,
      [nombre, descripcion, precio, imagen_url, categoria_id]
    );
    const producto_id = result.rows[0].id;
    if (inventario && inventario.length > 0) {
      for (const item of inventario) {
        await pool.query(
          `INSERT INTO inventario (producto_id, talla, color, stock, codigo_hex) VALUES ($1, $2, $3, $4, $5)`,
          [producto_id, item.talla, item.color, item.stock, item.codigo_hex]
        );
      }
    }
    res.status(201).json({ mensaje: 'Producto creado', producto: result.rows[0] });
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al crear producto', error: err.message });
  }
};

module.exports = { getCategorias, getProductos, getProductoById, crearProducto };