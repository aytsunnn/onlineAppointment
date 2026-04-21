const supabase = require('./src/config/supabase');

async function testSupabase() {
  console.log('Testing Supabase connection...');
  
  try {
    // Проверка подключения - получаем список таблиц
    const { data, error } = await supabase
      .from('users')
      .select('count')
      .limit(1);
    
    if (error) {
      console.error('Error:', error.message);
      return;
    }
    
    console.log('✅ Supabase connection successful!');
    console.log('Users table is accessible');
    
    // Проверим все таблицы
    const tables = ['users', 'services', 'appointments', 'reviews'];
    for (const table of tables) {
      const { error: tableError } = await supabase
        .from(table)
        .select('count')
        .limit(1);
      
      if (tableError) {
        console.log(`❌ Table '${table}': ${tableError.message}`);
      } else {
        console.log(`✅ Table '${table}': OK`);
      }
    }
    
  } catch (err) {
    console.error('Connection failed:', err.message);
  }
}

testSupabase();
