const reportsController = {};
const pool = require('../config/db');

// Dashboard de reportes
reportsController.renderReports = async (req, res) => {
    try {
        // Estadísticas generales
        const [totalRooms] = await pool.query('SELECT COUNT(*) as total FROM rooms');
        const [availableRooms] = await pool.query('SELECT COUNT(*) as total FROM rooms WHERE status = "DISPONIBLE"');
        const [occupiedRooms] = await pool.query('SELECT COUNT(*) as total FROM rooms WHERE status = "OCUPADA"');
        const [totalClients] = await pool.query('SELECT COUNT(*) as total FROM clients');
        const [activeReservations] = await pool.query('SELECT COUNT(*) as total FROM reservations WHERE status = "CONFIRMADA"');
        const [totalRevenue] = await pool.query('SELECT SUM(total) as revenue FROM reservations WHERE status = "CERRADA"');
        
        // Reservas recientes
        const [recentReservations] = await pool.query(`
            SELECT r.*, c.fullname as client_name, rm.number as room_number
            FROM reservations r
            JOIN clients c ON r.client_id = c.id
            JOIN rooms rm ON r.room_id = rm.id
            ORDER BY r.start_date DESC
            LIMIT 10
        `);
        
        res.render('reports/dashboard', {
            title: 'Reportes',
            stats: {
                totalRooms: totalRooms[0].total,
                availableRooms: availableRooms[0].total,
                occupiedRooms: occupiedRooms[0].total,
                totalClients: totalClients[0].total,
                activeReservations: activeReservations[0].total,
                totalRevenue: totalRevenue[0].revenue || 0
            },
            recentReservations
        });
    } catch (error) {
        console.error(error);
        req.flash('error_msg', 'Error al cargar reportes');
        res.redirect('/dashboard');
    }
};

module.exports = reportsController;
