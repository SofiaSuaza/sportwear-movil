const express = require('express');
const cors = require('cors');
require('dotenv').config();
require('./src/config/db');

const app = express();

app.use(cors({
  origin: '*',
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));
app.use(express.json());

app.use('/api/auth', require('./src/routes/authRoutes'));
app.use('/api/productos', require('./src/routes/productosRoutes'));
app.use('/api/pedidos', require('./src/routes/pedidosRoutes'));
app.use('/api/pagos', require('./src/routes/pagosRoutes'));
app.use('/api/notificaciones', require('./src/routes/notificacionesRoutes'));

app.get('/', (req, res) => {
  res.json({ mensaje: '🎽 Sportwear API funcionando!' });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`🚀 Servidor corriendo en el puerto ${PORT}`);
});