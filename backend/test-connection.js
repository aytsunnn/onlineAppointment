const { Pool } = require('pg');
require('dotenv').config();

const connectionString = 'postgresql://postgres.kdzewixxqllxvcutvexv:hrp-B4r-Lsy-LhU@aws-0-eu-central-1.pooler.supabase.com:6543/postgres';

console.log('Testing connection to Supabase...');
console.log('Connection string:', connectionString.replace(/:[^:@]+@/, ':****@'));

const pool = new Pool({
  connectionString: connectionString,
  ssl: {
    rejectUnauthorized: false
  }
});

pool.query('SELECT NOW()', (err, res) => {
  if (err) {
    console.error('Connection failed:', err.message);
    console.error('Error code:', err.code);
  } else {
    console.log('Connection successful!');
    console.log('Server time:', res.rows[0].now);
  }
  pool.end();
});
