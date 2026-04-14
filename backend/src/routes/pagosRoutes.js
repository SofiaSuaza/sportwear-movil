const express = require('express');
const router = express.Router();
const { getSaldoPendiente, registrarPago, getHistorialPagos } = require('../controllers/pagosController');
const { verificarToken } = require('../middleware/auth');

router.get('/saldo', verificarToken, getSaldoPendiente);
router.post('/', verificarToken, registrarPago);
router.get('/historial', verificarToken, getHistorialPagos);

module.exports = router;