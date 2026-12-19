require('dotenv').config({ path: '../config/.env' });
const express = require('express');
const cors = require('cors');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// Basic health check route
app.get('/api/health', (req, res) => {
    res.json({ status: 'success', message: 'Travo Backend is running.' });
});

// Map Proxy Routes
const mapRoutes = require('../routes/map.routes');
app.use('/api/maps', mapRoutes);

app.listen(PORT, () => {
    console.log(`Server is running on port ${PORT}`);
});
