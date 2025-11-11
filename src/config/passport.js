const passport = require('passport');
const LocalStrategy = require('passport-local').Strategy;
const pool = require('../config/db');
const bcrypt = require('bcryptjs');

passport.use(new LocalStrategy({
    usernameField: 'username',
    passwordField: 'password'
}, async (username, password, done) => {
    const [rows] = await pool.query('SELECT * FROM users WHERE username = ?', [username]);
    if (rows.length <= 0) {
        return done(null, false, { message: 'Usuario no encontrado.' });
    }
    const user = rows[0];
    const validPassword = await bcrypt.compare(password, user.password);
    if (validPassword) {
        return done(null, user, { message: 'Bienvenido ' + user.username });
    } else {
        return done(null, false, { message: 'Contraseña incorrecta' });
    }
}));

passport.serializeUser((user, done) => {
    done(null, user.id);
});

passport.deserializeUser(async (id, done) => {
    const [rows] = await pool.query('SELECT * FROM users WHERE id = ?', [id]);
    done(null, rows[0]);
});