const pool = require('../config/db');

const getSaldoPendiente = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT p.id, p.total, p.estado, p.creado_en,
       COALESCE(SUM(pa.monto), 0) as pagado,
       p.total - COALESCE(SUM(pa.monto), 0) as saldo_pendiente
       FROM pedidos p LEFT JOIN pagos pa ON pa.pedido_id = p.id
       WHERE p.usuario_id = $1 GROUP BY p.id HAVING p.total - COALESCE(SUM(pa.monto), 0) > 0`,
      [req.usuario.id]
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al obtener saldo', error: err.message });
  }
};

const registrarPago = async (req, res) => {
  const { pedido_id, metodo_pago, monto } = req.body;
  try {
    const result = await pool.query(
      `INSERT INTO pagos (pedido_id, metodo_pago, monto) VALUES ($1, $2, $3) RETURNING *`,
      [pedido_id, metodo_pago, monto]
    );
    res.status(201).json({ mensaje: 'Pago registrado', pago: result.rows[0] });
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al registrar pago', error: err.message });
  }
};

const getHistorialPagos = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT pa.*, p.total, p.estado FROM pagos pa
       JOIN pedidos p ON p.id = pa.pedido_id WHERE p.usuario_id = $1 ORDER BY pa.fecha DESC`,
      [req.usuario.id]
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al obtener historial', error: err.message });
  }
};

module.exports = { getSaldoPendiente, registrarPago, getHistorialPagos };