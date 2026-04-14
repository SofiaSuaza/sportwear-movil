const pool = require('../config/db');

const crearPedido = async (req, res) => {
  const { items } = req.body;
  const usuario_id = req.usuario.id;
  try {
    let total = 0;
    for (const item of items) {
      const prod = await pool.query(`SELECT precio FROM productos WHERE id = $1`, [item.producto_id]);
      total += prod.rows[0].precio * item.cantidad;
    }
    const pedido = await pool.query(
      `INSERT INTO pedidos (usuario_id, total) VALUES ($1, $2) RETURNING *`,
      [usuario_id, total]
    );
    const pedido_id = pedido.rows[0].id;
    for (const item of items) {
      const prod = await pool.query(`SELECT precio FROM productos WHERE id = $1`, [item.producto_id]);
      await pool.query(
        `INSERT INTO detalle_pedido (pedido_id, producto_id, talla, color, cantidad, precio_unitario)
         VALUES ($1, $2, $3, $4, $5, $6)`,
        [pedido_id, item.producto_id, item.talla, item.color, item.cantidad, prod.rows[0].precio]
      );
      await pool.query(
        `UPDATE inventario SET stock = stock - $1 WHERE producto_id = $2 AND talla = $3 AND color = $4`,
        [item.cantidad, item.producto_id, item.talla, item.color]
      );
    }
    await pool.query(
      `INSERT INTO notificaciones (usuario_id, titulo, mensaje) VALUES ($1, $2, $3)`,
      [usuario_id, 'Pedido confirmado', `Tu pedido #${pedido_id} ha sido recibido. Total: $${total}`]
    );
    res.status(201).json({ mensaje: 'Pedido creado', pedido: pedido.rows[0] });
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al crear pedido', error: err.message });
  }
};

const getMisPedidos = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT p.*, json_agg(json_build_object('producto', pr.nombre, 'cantidad', dp.cantidad,
       'talla', dp.talla, 'color', dp.color, 'precio', dp.precio_unitario)) as items
       FROM pedidos p JOIN detalle_pedido dp ON dp.pedido_id = p.id
       JOIN productos pr ON pr.id = dp.producto_id
       WHERE p.usuario_id = $1 GROUP BY p.id ORDER BY p.creado_en DESC`,
      [req.usuario.id]
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al obtener pedidos', error: err.message });
  }
};

const getPedidoById = async (req, res) => {
  try {
    const pedido = await pool.query(`SELECT * FROM pedidos WHERE id = $1 AND usuario_id = $2`, [req.params.id, req.usuario.id]);
    if (pedido.rows.length === 0) return res.status(404).json({ mensaje: 'Pedido no encontrado' });
    const detalle = await pool.query(
      `SELECT dp.*, p.nombre, p.imagen_url FROM detalle_pedido dp JOIN productos p ON p.id = dp.producto_id WHERE dp.pedido_id = $1`,
      [req.params.id]
    );
    res.json({ ...pedido.rows[0], items: detalle.rows });
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al obtener pedido', error: err.message });
  }
};

const actualizarEstadoPedido = async (req, res) => {
  const { estado } = req.body;
  const estados = ['Pendiente', 'En preparación', 'Enviado', 'Entregado', 'Cancelado'];
  if (!estados.includes(estado)) return res.status(400).json({ mensaje: 'Estado inválido' });
  try {
    const pedido = await pool.query(
      `UPDATE pedidos SET estado = $1 WHERE id = $2 RETURNING *, usuario_id`,
      [estado, req.params.id]
    );
    await pool.query(
      `INSERT INTO notificaciones (usuario_id, titulo, mensaje) VALUES ($1, $2, $3)`,
      [pedido.rows[0].usuario_id, 'Estado de pedido actualizado', `Tu pedido #${req.params.id} ahora está: ${estado}`]
    );
    res.json({ mensaje: 'Estado actualizado', pedido: pedido.rows[0] });
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al actualizar estado', error: err.message });
  }
};

const getTodosPedidos = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT p.*, u.nombre as cliente, u.email FROM pedidos p
       JOIN usuarios u ON u.id = p.usuario_id ORDER BY p.creado_en DESC`
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al obtener pedidos', error: err.message });
  }
};

module.exports = { crearPedido, getMisPedidos, getPedidoById, actualizarEstadoPedido, getTodosPedidos };