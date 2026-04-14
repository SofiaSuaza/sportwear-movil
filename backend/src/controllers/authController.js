const pool = require('../config/db');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
require('dotenv').config();

const registro = async (req, res) => {
  const { identificacion, nombre, apellido, email, telefono, direccion, contrasena } = req.body;
  try {
    const hash = await bcrypt.hash(contrasena, 10);
    const result = await pool.query(
      `INSERT INTO usuarios (identificacion, nombre, apellido, email, telefono, direccion, contrasena, rol_id)
       VALUES ($1, $2, $3, $4, $5, $6, $7, 2) RETURNING id, nombre, email`,
      [identificacion, nombre, apellido, email, telefono, direccion, hash]
    );
    res.status(201).json({ mensaje: 'Usuario registrado', usuario: result.rows[0] });
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al registrar', error: err.message });
  }
};

const login = async (req, res) => {
  const { email, contrasena } = req.body;
  try {
    const result = await pool.query(
      `SELECT u.*, r.nombre as rol FROM usuarios u JOIN roles r ON u.rol_id = r.id WHERE u.email = $1`,
      [email]
    );
    if (result.rows.length === 0) return res.status(404).json({ mensaje: 'Usuario no encontrado' });
    const usuario = result.rows[0];
    const valido = await bcrypt.compare(contrasena, usuario.contrasena);
    if (!valido) return res.status(401).json({ mensaje: 'Contraseña incorrecta' });
    const token = jwt.sign({ id: usuario.id, rol: usuario.rol }, process.env.JWT_SECRET, { expiresIn: '7d' });
    res.json({ token, usuario: { id: usuario.id, nombre: usuario.nombre, email: usuario.email, rol: usuario.rol } });
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al iniciar sesión', error: err.message });
  }
};

const perfil = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT id, identificacion, nombre, apellido, email, telefono, direccion FROM usuarios WHERE id = $1`,
      [req.usuario.id]
    );
    res.json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al obtener perfil', error: err.message });
  }
};

const actualizarPerfil = async (req, res) => {
  const { nombre, apellido, telefono, direccion } = req.body;
  try {
    const result = await pool.query(
      `UPDATE usuarios SET nombre=$1, apellido=$2, telefono=$3, direccion=$4 WHERE id=$5 RETURNING id, nombre, apellido, email, telefono, direccion`,
      [nombre, apellido, telefono, direccion, req.usuario.id]
    );
    res.json({ mensaje: 'Perfil actualizado', usuario: result.rows[0] });
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al actualizar perfil', error: err.message });
  }
};

const recuperarContrasena = async (req, res) => {
  const { email } = req.body;
  try {
    const result = await pool.query('SELECT id, nombre FROM usuarios WHERE email = $1', [email]);
    if (result.rows.length === 0) {
      return res.json({ mensaje: 'Si el correo existe, recibirás instrucciones.' });
    }
    res.json({ mensaje: 'Si el correo existe, recibirás instrucciones.' });
  } catch (err) {
    res.status(500).json({ mensaje: 'Error al procesar solicitud', error: err.message });
  }
};

module.exports = { registro, login, perfil, actualizarPerfil, recuperarContrasena };

