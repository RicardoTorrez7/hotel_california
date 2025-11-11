const roomController = {};
const pool = require('../config/db');

// Listar todas las habitaciones
roomController.listRooms = async (req, res) => {
    try {
        const [rooms] = await pool.query('SELECT * FROM rooms ORDER BY number');
        res.render('rooms/list', { title: 'Habitaciones', rooms });
    } catch (error) {
        console.error(error);
        req.flash('error_msg', 'Error al cargar habitaciones');
        res.redirect('/dashboard');
    }
};

// Renderizar formulario para agregar habitación
roomController.renderAddRoom = (req, res) => {
    res.render('rooms/add', { title: 'Agregar Habitación' });
};

// Agregar nueva habitación
roomController.addRoom = async (req, res) => {
    try {
        const { number, type, price, status } = req.body;
        const newRoom = { number, type, price, status };
        await pool.query('INSERT INTO rooms SET ?', [newRoom]);
        req.flash('success_msg', 'Habitación agregada exitosamente');
        res.redirect('/rooms');
    } catch (error) {
        console.error(error);
        req.flash('error_msg', 'Error al agregar habitación');
        res.redirect('/rooms/add');
    }
};

// Renderizar formulario para editar habitación
roomController.renderEditRoom = async (req, res) => {
    try {
        const { id } = req.params;
        const [rooms] = await pool.query('SELECT * FROM rooms WHERE id = ?', [id]);
        if (rooms.length > 0) {
            res.render('rooms/edit', { title: 'Editar Habitación', room: rooms[0] });
        } else {
            req.flash('error_msg', 'Habitación no encontrada');
            res.redirect('/rooms');
        }
    } catch (error) {
        console.error(error);
        req.flash('error_msg', 'Error al cargar habitación');
        res.redirect('/rooms');
    }
};

// Actualizar habitación
roomController.updateRoom = async (req, res) => {
    try {
        const { id } = req.params;
        const { number, type, price, status } = req.body;
        await pool.query('UPDATE rooms SET number = ?, type = ?, price = ?, status = ? WHERE id = ?', 
            [number, type, price, status, id]);
        req.flash('success_msg', 'Habitación actualizada exitosamente');
        res.redirect('/rooms');
    } catch (error) {
        console.error(error);
        req.flash('error_msg', 'Error al actualizar habitación');
        res.redirect('/rooms');
    }
};

// Eliminar habitación
roomController.deleteRoom = async (req, res) => {
    try {
        const { id } = req.params;
        await pool.query('DELETE FROM rooms WHERE id = ?', [id]);
        req.flash('success_msg', 'Habitación eliminada exitosamente');
        res.redirect('/rooms');
    } catch (error) {
        console.error(error);
        req.flash('error_msg', 'Error al eliminar habitación');
        res.redirect('/rooms');
    }
};

module.exports = roomController;
