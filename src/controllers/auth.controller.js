const passport = require('passport');

const authController = {};

authController.renderLogin = (req, res) => {
    res.render('auth/login', { title: 'Iniciar Sesión' });
};

authController.login = passport.authenticate('local', {
    successRedirect: '/dashboard',
    failureRedirect: '/login',
    failureFlash: true
});

authController.logout = (req, res) => {
    req.logout(err => {
        if (err) {
            req.flash('error_msg', 'Logout error');
            return res.redirect('/dashboard');
        }
        req.flash('success_msg', 'Sesión cerrada correctamente.');
        res.redirect('/login');
    });
};

module.exports = authController;