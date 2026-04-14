const express = require('express');
const router = express.Router();
const { getMisNotificaciones, marcarLeida } = require('../controllers/notificacionesController');
const { verificarToken } = require('../middleware/auth');

router.get('/', verificarToken, getMisNotificaciones);
router.put('/:id/leida', verificarToken, marcarLeida);

module.exports = router;