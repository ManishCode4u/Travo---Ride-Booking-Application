const redis = require('redis');

const client = redis.createClient({
  url: process.env.REDIS_URL || 'redis://127.0.0.1:6379'
});

let isRedisConnected = false;
let errorLogged = false;

client.on('error', (err) => {
  if (!errorLogged) {
    console.warn('\x1b[33m%s\x1b[0m', '⚠️ Redis connection error. OTPs will fall back to local memory store.');
    errorLogged = true;
  }
});

client.on('connect', () => {
  console.log('\x1b[32m%s\x1b[0m', 'Redis Client Connected Successfully');
  isRedisConnected = true;
  errorLogged = false;
});

client.on('end', () => {
  isRedisConnected = false;
});

// Connect immediately, catch startup failures gracefully
(async () => {
  try {
    await client.connect();
  } catch (err) {
    // Error is already handled by the 'error' event listener above
  }
})();

module.exports = {
  get client() { return client; },
  get isConnected() { return isRedisConnected; }
};
