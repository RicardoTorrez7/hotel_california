const express = require('express');
const path = require('path');
const dotenv = require('dotenv');
const ejsLayouts = require('express-ejs-layouts');
const session = require('express-session');
const flash = require('connect-flash');
const passport = require('passport');

dotenv.config();
require('./src/config/passport');

const app = express();
require('./src/config/db');

// Settings
app.set('port', process.env.PORT || 3000);
app.set('views', path.join(__dirname, 'src/views'));
app.set('view engine', 'ejs');
app.use(ejsLayouts);
app.set('layout', 'layouts/main');


// Middlewares
app.use(express.urlencoded({ extended: false }));
app.use(express.json());
app.use(session({
    secret: 'mysecretsession',
    resave: false,
    saveUninitialized: false
}));
app.use(passport.initialize());
app.use(passport.session());
app.use(flash());

// Global Variables
app.use((req, res, next) => {
    res.locals.success_msg = req.flash('success_msg');
    res.locals.error_msg = req.flash('error_msg');
    res.locals.error = req.flash('error');
    res.locals.user = req.user || null;
    next();
});

// Routes
app.use(require('./src/routes/auth.routes'));
app.use(require('./src/routes/index.routes'));
app.use(require('./src/routes/users.routes'));
app.use(require('./src/routes/rooms.routes'));
app.use(require('./src/routes/clients.routes'));
app.use(require('./src/routes/reservations.routes'));
app.use(require('./src/routes/reports.routes'));
app.use(require('./src/routes/settings.routes'));

// Static Files
app.use(express.static(path.join(__dirname, 'public')));

// Starting the server
app.listen(app.get('port'), () => {
    console.log('Server on port', app.get('port'));
});
