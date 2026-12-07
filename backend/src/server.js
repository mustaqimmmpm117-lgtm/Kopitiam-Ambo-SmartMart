require('dotenv').config();
const app = require('./app');
const { validateEnv } = require('./db');

const PORT = process.env.PORT || 3000;

try {
  validateEnv();
} catch (err) {
  console.error(`[STARTUP ERROR] ${err.message}`);
  process.exit(1);
}

app.listen(PORT, '0.0.0.0', () => {
  console.log(`SmartMart API running on port ${PORT}`);
});