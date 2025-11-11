module.exports = {
    isLoggedIn(req, res, next) {
        if (req.isAuthenticated()) {
            return next();
        }
        return res.redirect('/login');
    },
    hasRole(...roles) {
        return (req, res, next) => {
            if (!roles.includes(req.user.role)) {
                req.flash('error_msg', 'No tiene permisos para acceder a este recurso.');
                return res.redirect('/dashboard');
            }
            next();
        }
    }
};