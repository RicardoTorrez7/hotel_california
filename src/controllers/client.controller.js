const clientController = {};
const pool = require('../config/db');

// Listar todos los clientes
clientController.listClients = async (req, res) => {
    try {
        const [clients] = await pool.query('SELECT * FROM clients ORDER BY fullname');
        res.render('clients/list', { title: 'Clientes', clients });
    } catch (error) {
        console.error(error);
        req.flash('error_msg', 'Error al cargar clientes');
        res.redirect('/dashboard');
    }
};

// Renderizar formulario para agregar cliente
clientController.renderAddClient = (req, res) => {
    res.render('clients/add', { title: 'Agregar Cliente' });
};

// Agregar nuevo cliente
clientController.addClient = async (req, res) => {
    try {
        const { cedula, fullname, phone, email } = req.body;
        const newClient = { cedula, fullname, phone, email };
        await pool.query('INSERT INTO clients SET ?', [newClient]);
        req.flash('success_msg', 'Cliente agregado exitosamente');
        res.redirect('/clients');
    } catch (error) {
        console.error(error);
        req.flash('error_msg', 'Error al agregar cliente');
        res.redirect('/clients/add');
    }
};

// Renderizar formulario para editar cliente
clientController.renderEditClient = async (req, res) => {
    try {
        const { id } = req.params;
        const [clients] = await pool.query('SELECT * FROM clients WHERE id = ?', [id]);
        if (clients.length > 0) {
            res.render('clients/edit', { title: 'Editar Cliente', client: clients[0] });
        } else {
            req.flash('error_msg', 'Cliente no encontrado');
            res.redirect('/clients');
        }
    } catch (error) {
        console.error(error);
        req.flash('error_msg', 'Error al cargar cliente');
        res.redirect('/clients');
    }
};

// Actualizar cliente
clientController.updateClient = async (req, res) => {
    try {
        const { id } = req.params;
        const { cedula, fullname, phone, email } = req.body;
        await pool.query('UPDATE clients SET cedula = ?, fullname = ?, phone = ?, email = ? WHERE id = ?', 
            [cedula, fullname, phone, email, id]);
        req.flash('success_msg', 'Cliente actualizado exitosamente');
        res.redirect('/clients');
    } catch (error) {
        console.error(error);
        req.flash('error_msg', 'Error al actualizar cliente');
        res.redirect('/clients');
    }
};

// Eliminar cliente
clientController.deleteClient = async (req, res) => {
    try {
        const { id } = req.params;
        await pool.query('DELETE FROM clients WHERE id = ?', [id]);
        req.flash('success_msg', 'Cliente eliminado exitosamente');
        res.redirect('/clients');
    } catch (error) {
        console.error(error);
        req.flash('error_msg', 'Error al eliminar cliente. Puede tener reservas asociadas.');
        res.redirect('/clients');
    }
};

module.exports = clientController;
