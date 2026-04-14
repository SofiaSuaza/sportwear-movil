const express = require('express');
const router = express.Router();
const { crearPedido, getMisPedidos, getPedidoById, actualizarEstadoPedido, getTodosPedidos } = require('../controllers/pedidosController');
const { verificarToken, esAdmin } = require('../middleware/auth');

router.post('/', verificarToken, crearPedido);
router.get('/mis-pedidos', verificarToken, getMisPedidos);
router.get('/todos', verificarToken, esAdmin, getTodosPedidos);
router.get('/:id', verificarToken, getPedidoById);
router.put('/:id/estado', verificarToken, esAdmin, actualizarEstadoPedido);

module.exports = router;