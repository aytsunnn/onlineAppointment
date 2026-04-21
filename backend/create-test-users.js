const supabase = require('./src/config/supabase');
const bcrypt = require('bcryptjs');

async function createTestUsers() {
  console.log('Creating test users...\n');
  
  try {
    const passwordHash = await bcrypt.hash('123456', 10);
    
    // Создаём мастера
    const { data: master, error: masterError } = await supabase
      .from('users')
      .insert([
        {
          email: 'master@test.com',
          password_hash: passwordHash,
          name: 'Мастер Мария',
          role: 'master',
          phone: '+7 999 123-45-67'
        }
      ])
      .select();
    
    if (masterError && masterError.code !== '23505') {
      console.error('Master error:', masterError.message);
    } else if (masterError?.code === '23505') {
      console.log('⚠️  Master already exists');
    } else {
      console.log('✅ Master created!');
      console.log('   Email: master@test.com');
      console.log('   Password: 123456\n');
    }
    
    // Создаём клиента
    const { data: client, error: clientError } = await supabase
      .from('users')
      .insert([
        {
          email: 'client@test.com',
          password_hash: passwordHash,
          name: 'Клиент Анна',
          role: 'client',
          phone: '+7 999 987-65-43'
        }
      ])
      .select();
    
    if (clientError && clientError.code !== '23505') {
      console.error('Client error:', clientError.message);
    } else if (clientError?.code === '23505') {
      console.log('⚠️  Client already exists');
    } else {
      console.log('✅ Client created!');
      console.log('   Email: client@test.com');
      console.log('   Password: 123456\n');
    }
    
    console.log('\n📋 Summary:');
    console.log('Admin:  admin@test.com  / 123456');
    console.log('Master: master@test.com / 123456');
    console.log('Client: client@test.com / 123456');
    
  } catch (err) {
    console.error('Failed:', err.message);
  }
}

createTestUsers();
