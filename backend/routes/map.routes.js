const express = require('express');
const router = express.Router();
const mapController = require('../controllers/map.controller');

router.get('/directions', mapController.getDirections);

module.exports = router;
