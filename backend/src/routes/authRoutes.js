const express = require('express');
const router = express.Router();
const { registro, login, perfil, actualizarPerfil, recuperarContrasena } = require('../controllers/authController');
const { verificarToken } = require('../middleware/auth');

router.post('/registro', registro);
router.post('/login', login);
router.post('/recuperar', recuperarContrasena);
router.get('/perfil', verificarToken, perfil);
router.put('/perfil', verificarToken, actualizarPerfil);

module.exports = router;