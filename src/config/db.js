const mysql = require('mysql2/promise');
const { database } = require('./keys');

const pool = mysql.createPool(database);

pool.getConnection()
    .then(connection => {
        connection.release();
        console.log('DB is Connected');
    })
    .catch(err => {
        console.error('DB Connection Error:', err);
    });

module.exports = pool;