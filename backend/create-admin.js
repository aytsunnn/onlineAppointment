const supabase = require('./src/config/supabase');
const bcrypt = require('bcryptjs');

async function createAdmin() {
  console.log('Creating admin user...');
  
  try {
    // Хешируем пароль
    const passwordHash = await bcrypt.hash('123456', 10);
    
    // Создаём администратора
    const { data, error } = await supabase
      .from('users')
      .insert([
        {
          email: 'admin@test.com',
          password_hash: passwordHash,
          name: 'Admin',
          role: 'admin',
          phone: null
        }
      ])
      .select();
    
    if (error) {
      if (error.code === '23505') {
        console.log('⚠️  Admin already exists');
        return;
      }
      console.error('Error:', error.message);
      return;
    }
    
    console.log('✅ Admin created successfully!');
    console.log('Email: admin@test.com');
    console.log('Password: 123456');
    console.log('Role: admin');
    
  } catch (err) {
    console.error('Failed to create admin:', err.message);
  }
}

createAdmin();
