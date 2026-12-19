const jwtService = require('../services/jwt.service');
const User = require('../models/user.model');
const Captain = require('../models/captain.model');
const { sendResponse } = require('../utils/response.util');

const protect = async (req, res, next) => {
  try {
    let token;
    if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
      token = req.headers.authorization.split(' ')[1];
    }

    if (!token) {
      return sendResponse(res, 401, false, 'Not authorized, no token provided');
    }

    const decoded = jwtService.verifyToken(token);
    let user;
    if (decoded.role === 'captain') {
      user = await Captain.findById(decoded.userId).select('-__v');
    } else {
      user = await User.findById(decoded.userId).select('-__v');
    }
    
    if (!user) {
      return sendResponse(res, 401, false, 'User belonging to this token no longer exists');
    }

    req.user = user;
    next();
  } catch (error) {
    return sendResponse(res, 401, false, 'Not authorized, token failed');
  }
};

const authorize = (...roles) => {
  return (req, res, next) => {
    if (!roles.includes(req.user.role)) {
      return sendResponse(res, 403, false, 'User role is not authorized to access this route');
    }
    next();
  };
};

module.exports = { protect, authorize };
