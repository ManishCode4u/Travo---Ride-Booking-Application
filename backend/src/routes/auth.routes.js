const express = require('express');
const { sendOtp, verifyOtp, updateName } = require('../controllers/auth.controller');
const { protect } = require('../middlewares/auth.middleware');

const router = express.Router();

router.post('/send-otp', sendOtp);
router.post('/verify-otp', verifyOtp);
router.put('/update-name', protect, updateName);

module.exports = router;
