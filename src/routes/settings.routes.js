const express = require('express');
const router = express.Router();
const { isLoggedIn, hasRole } = require('../middlewares/auth');

// Configuración (solo Admin)
router.get('/settings', isLoggedIn, hasRole('Admin'), (req, res) => {
    res.render('settings/index', { title: 'Configuración' });
});

module.exports = router;
