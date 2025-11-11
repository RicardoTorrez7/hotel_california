const userController = {};
const pool = require('../config/db');
const bcrypt = require('bcryptjs');

userController.renderAddUser = (req, res) => {
    res.render('users/add', { title: 'Crear Usuario' });
};

userController.addUser = async (req, res) => {
    const { username, password, fullname, role } = req.body;
    const newUser = {
        username,
        password,
        fullname,
        role
    };
    newUser.password = await bcrypt.hash(password, 10);
    await pool.query('INSERT INTO users set ?', [newUser]);
    req.flash('success_msg', 'Usuario creado exitosamente');
    res.redirect('/dashboard');
};

module.exports = userController;