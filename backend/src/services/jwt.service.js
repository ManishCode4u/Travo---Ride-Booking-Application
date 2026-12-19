const jwt = require('jsonwebtoken');

class JwtService {
  generateToken(payload, expiresIn = '7d') {
    const secret = process.env.JWT_SECRET || 'fallback_secret_for_development';
    return jwt.sign(payload, secret, { expiresIn });
  }

  verifyToken(token) {
    const secret = process.env.JWT_SECRET || 'fallback_secret_for_development';
    try {
      return jwt.verify(token, secret);
    } catch (error) {
      throw new Error('Invalid or expired token');
    }
  }
}

module.exports = new JwtService();
