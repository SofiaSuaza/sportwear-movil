const pool = require('../config/db');

const getMisNotificaciones = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT * FROM notificaciones WHERE usuario_id = $1 ORDER BY creado_en DESC`,
      [req.usuario.id]
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al obtener notificaciones', error: err.message });
  }
};

const marcarLeida = async (req, res) => {
  try {
    await pool.query(`UPDATE notificaciones SET leida = true WHERE id = $1 AND usuario_id = $2`, [req.params.id, req.usuario.id]);
    res.json({ mensaje: 'Notificación marcada como leída' });
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al marcar notificación', error: err.message });
  }
};

module.exports = { getMisNotificaciones, marcarLeida };