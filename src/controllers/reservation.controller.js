const reservationController = {};
const pool = require('../config/db');

// Listar todas las reservas
reservationController.listReservations = async (req, res) => {
    try {
        const [reservations] = await pool.query(`
            SELECT r.*, c.fullname as client_name, c.cedula, rm.number as room_number, rm.type as room_type
            FROM reservations r
            JOIN clients c ON r.client_id = c.id
            JOIN rooms rm ON r.room_id = rm.id
            ORDER BY r.start_date DESC
        `);
        res.render('reservations/list', { title: 'Reservas', reservations });
    } catch (error) {
        console.error(error);
        req.flash('error_msg', 'Error al cargar reservas');
        res.redirect('/dashboard');
    }
};

// Renderizar formulario para agregar reserva
reservationController.renderAddReservation = async (req, res) => {
    try {
        const [clients] = await pool.query('SELECT * FROM clients ORDER BY fullname');
        const [rooms] = await pool.query('SELECT * FROM rooms WHERE status = "DISPONIBLE" ORDER BY number');
        res.render('reservations/add', { title: 'Nueva Reserva', clients, rooms });
    } catch (error) {
        console.error(error);
        req.flash('error_msg', 'Error al cargar formulario');
        res.redirect('/reservations');
    }
};

// Agregar nueva reserva
reservationController.addReservation = async (req, res) => {
    try {
        const { client_id, room_id, start_date, end_date, total, status } = req.body;
        const newReservation = { client_id, room_id, start_date, end_date, total, status };
        await pool.query('INSERT INTO reservations SET ?', [newReservation]);
        
        // Actualizar estado de la habitación si la reserva está confirmada
        if (status === 'CONFIRMADA') {
            await pool.query('UPDATE rooms SET status = "OCUPADA" WHERE id = ?', [room_id]);
        }
        
        req.flash('success_msg', 'Reserva creada exitosamente');
        res.redirect('/reservations');
    } catch (error) {
        console.error(error);
        req.flash('error_msg', 'Error al crear reserva');
        res.redirect('/reservations/add');
    }
};

// Renderizar formulario para editar reserva
reservationController.renderEditReservation = async (req, res) => {
    try {
        const { id } = req.params;
        const [reservations] = await pool.query(`
            SELECT r.*, c.fullname as client_name, rm.number as room_number
            FROM reservations r
            JOIN clients c ON r.client_id = c.id
            JOIN rooms rm ON r.room_id = rm.id
            WHERE r.id = ?
        `, [id]);
        
        if (reservations.length > 0) {
            const [clients] = await pool.query('SELECT * FROM clients ORDER BY fullname');
            const [rooms] = await pool.query('SELECT * FROM rooms ORDER BY number');
            res.render('reservations/edit', { 
                title: 'Editar Reserva', 
                reservation: reservations[0],
                clients,
                rooms
            });
        } else {
            req.flash('error_msg', 'Reserva no encontrada');
            res.redirect('/reservations');
        }
    } catch (error) {
        console.error(error);
        req.flash('error_msg', 'Error al cargar reserva');
        res.redirect('/reservations');
    }
};

// Actualizar reserva
reservationController.updateReservation = async (req, res) => {
    try {
        const { id } = req.params;
        const { client_id, room_id, start_date, end_date, total, status } = req.body;
        
        // Obtener estado anterior
        const [oldReservation] = await pool.query('SELECT * FROM reservations WHERE id = ?', [id]);
        
        await pool.query(
            'UPDATE reservations SET client_id = ?, room_id = ?, start_date = ?, end_date = ?, total = ?, status = ? WHERE id = ?', 
            [client_id, room_id, start_date, end_date, total, status, id]
        );
        
        // Actualizar estado de habitación según el nuevo estado de la reserva
        if (status === 'CERRADA' || status === 'CANCELADA') {
            await pool.query('UPDATE rooms SET status = "DISPONIBLE" WHERE id = ?', [room_id]);
        } else if (status === 'CONFIRMADA') {
            await pool.query('UPDATE rooms SET status = "OCUPADA" WHERE id = ?', [room_id]);
        }
        
        req.flash('success_msg', 'Reserva actualizada exitosamente');
        res.redirect('/reservations');
    } catch (error) {
        console.error(error);
        req.flash('error_msg', 'Error al actualizar reserva');
        res.redirect('/reservations');
    }
};

// Eliminar reserva
reservationController.deleteReservation = async (req, res) => {
    try {
        const { id } = req.params;
        
        // Obtener info de la reserva antes de eliminar
        const [reservation] = await pool.query('SELECT * FROM reservations WHERE id = ?', [id]);
        
        if (reservation.length > 0) {
            await pool.query('DELETE FROM reservations WHERE id = ?', [id]);
            
            // Liberar la habitación
            await pool.query('UPDATE rooms SET status = "DISPONIBLE" WHERE id = ?', [reservation[0].room_id]);
            
            req.flash('success_msg', 'Reserva eliminada exitosamente');
        } else {
            req.flash('error_msg', 'Reserva no encontrada');
        }
        
        res.redirect('/reservations');
    } catch (error) {
        console.error(error);
        req.flash('error_msg', 'Error al eliminar reserva');
        res.redirect('/reservations');
    }
};

module.exports = reservationController;
