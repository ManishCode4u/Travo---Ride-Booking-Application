const axios = require('axios');
const redisUtil = require('../utils/redis.util');

const memoryOtpStore = new Map();

class OtpService {
  generateOtp() {
    return Math.floor(100000 + Math.random() * 900000).toString();
  }

  async saveOtp(phone, otp, ttlMinutes = 5) {
    const expiresAt = Date.now() + ttlMinutes * 60 * 1000;
    
    // Fallback logic
    if (redisUtil.isConnected) {
      await redisUtil.client.setEx(`otp:${phone}`, ttlMinutes * 60, JSON.stringify({ otp, expiresAt }));
    } else {
      memoryOtpStore.set(phone, { otp, expiresAt });
    }
    
    // Log the OTP for local development and debugging
    console.log(`\n=== OTP for ${phone} is: ${otp} ===\n`);
    
    try {
      // phone should be 10 digits here. MSG91 requires regional code for India.
      // So we must explicitly add 91 before the 10-digit number.
      let mobileWithCode = phone;
      if (phone.length === 10) {
        mobileWithCode = `91${phone}`;
      } else if (!phone.startsWith('91')) {
        mobileWithCode = `91${phone}`; // Fallback, though controller ensures 10 digits
      }
      
      const response = await axios.post(
        'https://control.msg91.com/api/v5/otp',
        {
          template_id: process.env.MSG91_TEMPLATE_ID || '',
          mobile: mobileWithCode,
          otp: otp
        },
        {
          headers: {
            'authkey': process.env.MSG91_API_KEY || '',
            'Content-Type': 'application/json'
          }
        }
      );
      
      console.log('MSG91 Response:', response.data);
      
      if (response.data.type === 'error') {
        const errorMsg = response.data.message || 'MSG91 API internal error';
        if (errorMsg.toLowerCase().includes('verified')) {
          console.warn(`[MSG91 Warning] The number ${mobileWithCode} is not verified for this trial account.`);
        }
        throw new Error(errorMsg);
      }
    } catch (error) {
      const apiErrorMsg = error.response?.data?.message || error.message;
      console.error('MSG91 Error Details: ', error.response?.data || error.message);
      
      // If MSG91 account is trial, verify checking is strict
      if (typeof apiErrorMsg === 'string' && apiErrorMsg.toLowerCase().includes('verified')) {
         throw new Error(`MSG91 Error: Please verify the number ${phone} in your MSG91 dashboard, or upgrade from trial mode.`);
      }
      
      throw new Error(`Failed to send OTP SMS via MSG91: ${apiErrorMsg}`);
    }

    return true;
  }

  async verifyOtp(phone, otp) {
    let record;
    
    if (redisUtil.isConnected) {
      const recordStr = await redisUtil.client.get(`otp:${phone}`);
      if (!recordStr) return false;
      record = JSON.parse(recordStr);
    } else {
      record = memoryOtpStore.get(phone);
      if (!record) return false;
    }
    
    if (Date.now() > record.expiresAt) {
      if (redisUtil.isConnected) await redisUtil.client.del(`otp:${phone}`);
      else memoryOtpStore.delete(phone);
      return false;
    }
    
    if (record.otp === otp) {
      if (redisUtil.isConnected) await redisUtil.client.del(`otp:${phone}`);
      else memoryOtpStore.delete(phone);
      return true;
    }
    
    return false;
  }
}

module.exports = new OtpService();
