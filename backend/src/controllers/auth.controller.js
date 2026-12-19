const User = require('../models/user.model');
const Captain = require('../models/captain.model');
const otpService = require('../services/otp.service');
const jwtService = require('../services/jwt.service');
const { sendResponse } = require('../utils/response.util');

// Helper to sanitize and validate phone numbers
const validatePhone = (phoneInput) => {
  if (!phoneInput) return null;
  
  // 1. Remove all non-digit characters (spaces, +, dashes, etc)
  let phone = phoneInput.toString().replace(/\D/g, '');
  
  // 2. If length is 12 and starts with 91, strip the 91 (user might have entered +91 or 91)
  if (phone.length === 12 && phone.startsWith('91')) {
    phone = phone.substring(2);
  }
  
  // 3. Ensure the result is exactly 10 digits
  if (!/^\d{10}$/.test(phone)) {
    return null;
  }
  
  return phone; // Returns the exact 10 digit number
};

const sendOtp = async (req, res, next) => {
  try {
    const { phone } = req.body;

    if (!phone) {
      return sendResponse(res, 400, false, 'Phone number is required');
    }

    const validPhone = validatePhone(phone);
    if (!validPhone) {
      return sendResponse(res, 400, false, 'Invalid phone format. Please provide a valid 10-digit mobile number.');
    }

    const otp = otpService.generateOtp();
    
    // Will automatically prepend 91 and interact with MSG91
    await otpService.saveOtp(validPhone, otp);

    return sendResponse(res, 200, true, 'OTP sent successfully');
  } catch (error) {
    // If the error comes from our service because of MSG91, we send it cleanly
    console.error('Send OTP Error:', error.message);
    return sendResponse(res, 400, false, error.message || 'Failed to send OTP');
  }
};

const verifyOtp = async (req, res, next) => {
  try {
    const { phone, otp, role = 'user' } = req.body;

    if (!phone || !otp) {
      return sendResponse(res, 400, false, 'Phone number and OTP are required');
    }

    const validPhone = validatePhone(phone);
    if (!validPhone) {
      return sendResponse(res, 400, false, 'Invalid phone format. Please provide a valid 10-digit mobile number.');
    }

    if (!['user', 'captain'].includes(role)) {
      return sendResponse(res, 400, false, 'Invalid role');
    }

    // Must verify against the 10-digit number since that's what we saved in Redis
    const isValid = await otpService.verifyOtp(validPhone, otp);

    if (!isValid) {
      return sendResponse(res, 400, false, 'Invalid or expired OTP');
    }

    let userAccount;
    
    if (role === 'captain') {
      userAccount = await Captain.findOne({ phone: validPhone });
      if (!userAccount) {
        userAccount = await Captain.create({ 
          phone: validPhone, 
          role: 'captain',
          vehicleType: req.body.vehicleType || 'Bike' 
        });
      }
    } else {
      userAccount = await User.findOne({ phone: validPhone });
      if (!userAccount) {
        userAccount = await User.create({ phone: validPhone, role: 'user' });
      }
    }

    const token = jwtService.generateToken({
      userId: userAccount._id,
      role: userAccount.role,
    });

    return sendResponse(res, 200, true, 'Authentication successful', {
      token,
      user: userAccount,
    });
  } catch (error) {
    next(error);
  }
};

const updateName = async (req, res, next) => {
  try {
    const { name } = req.body;
    
    if (!name) {
      return sendResponse(res, 400, false, 'Name is required');
    }

    const userId = req.user._id;
    let updatedUser;

    if (req.user.role === 'captain') {
      updatedUser = await Captain.findByIdAndUpdate(userId, { name }, { new: true });
    } else {
      updatedUser = await User.findByIdAndUpdate(userId, { name }, { new: true });
    }

    if (!updatedUser) {
      return sendResponse(res, 404, false, 'User not found');
    }

    return sendResponse(res, 200, true, 'Name updated successfully', { user: updatedUser });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  sendOtp,
  verifyOtp,
  updateName,
};
