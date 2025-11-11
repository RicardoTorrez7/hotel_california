const express = require('express');
const router = express.Router();
const reportsController = require('../controllers/reports.controller');
const { isLoggedIn } = require('../middlewares/auth');

// Dashboard de reportes (todos los usuarios autenticados)
router.get('/reports', isLoggedIn, reportsController.renderReports);

module.exports = router;
