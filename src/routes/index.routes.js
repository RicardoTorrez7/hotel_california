const express = require('express');
const router = express.Router();
const { isLoggedIn } = require('../middlewares/auth');

router.get('/dashboard', isLoggedIn, (req, res) => {
    const role = req.user.role;
    if (role === 'Admin') {
        res.render('admin_dashboard', { title: 'Panel de Administración' });
    } else if (role === 'Operador/Recepción') {
        res.render('operator_dashboard', { title: 'Panel de Operación' });
    } else if (role === 'Consulta') {
        res.render('consultant_dashboard', { title: 'Panel de Consulta' });
    } else {
        res.redirect('/login');
    }
});

module.exports = router;