const express = require('express');
const router = express.Router();
const { getCategorias, getProductos, getProductoById, crearProducto } = require('../controllers/productosController');
const { verificarToken, esAdmin } = require('../middleware/auth');

router.get('/categorias', getCategorias);
router.get('/', getProductos);
router.get('/:id', getProductoById);
router.post('/', verificarToken, esAdmin, crearProducto);

module.exports = router;