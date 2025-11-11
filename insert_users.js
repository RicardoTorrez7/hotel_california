const mysql = require('mysql2/promise');
require('dotenv').config();

async function insertUsers() {
    const connection = await mysql.createConnection({
        host: process.env.DB_HOST || 'localhost',
        user: process.env.DB_USER || 'root',
        password: process.env.DB_PASSWORD || '',
        database: process.env.DB_NAME || 'hotel_db'
    });

    try {
        // Check if users already exist
        const [existing] = await connection.query('SELECT username FROM users WHERE username IN (?, ?)', ['admin', 'operator']);
        
        if (existing.length > 0) {
            console.log('⚠️  Usuarios ya existen en la BD:');
            existing.forEach(u => console.log(`   - ${u.username}`));
            console.log('\n🔄 Eliminando usuarios existentes...');
            await connection.query('DELETE FROM users WHERE username IN (?, ?)', ['admin', 'operator']);
        }

        // Insert admin user
        await connection.query(
            'INSERT INTO users (username, password, fullname, role) VALUES (?, ?, ?, ?)',
            ['admin', '$2b$10$DjV9mWTfzVQj.F9IMrSlzemfvZg9IVTqGYsoJL7YEuXHBM3Y8sy86', 'Admin User', 'Admin']
        );
        console.log('✅ Usuario Admin insertado');

        // Insert operator user
        await connection.query(
            'INSERT INTO users (username, password, fullname, role) VALUES (?, ?, ?, ?)',
            ['operator', '$2b$10$0mSkzpD5eP8YhWQom4LqRue7Z7QJZQsL09qRXad5UK0p7ynVAOic6', 'Operator User', 'Operador/Recepción']
        );
        console.log('✅ Usuario Operador insertado');

        // Verify
        const [users] = await connection.query('SELECT id, username, fullname, role FROM users');
        console.log('\n📋 Usuarios en la base de datos:');
        users.forEach(u => {
            console.log(`   ID: ${u.id} | Usuario: ${u.username} | Nombre: ${u.fullname} | Rol: ${u.role}`);
        });

        console.log('\n🔑 Credenciales de acceso:');
        console.log('   Admin: username=admin, password=adminpass');
        console.log('   Operador: username=operator, password=operatorpass');

    } catch (error) {
        console.error('❌ Error:', error.message);
    } finally {
        await connection.end();
    }
}

insertUsers();
