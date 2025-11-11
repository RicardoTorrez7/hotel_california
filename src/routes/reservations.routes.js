const express = require('express');
const router = express.Router();
const reservationController = require('../controllers/reservation.controller');
const { isLoggedIn, hasRole } = require('../middlewares/auth');

// Listar reservas (Admin y Operador)
router.get('/reservations', isLoggedIn, hasRole('Admin', 'Operador/Recepción'), reservationController.listReservations);

// Agregar reserva (Admin y Operador)
router.get('/reservations/add', isLoggedIn, hasRole('Admin', 'Operador/Recepción'), reservationController.renderAddReservation);
router.post('/reservations/add', isLoggedIn, hasRole('Admin', 'Operador/Recepción'), reservationController.addReservation);

// Editar reserva (Admin y Operador)
router.get('/reservations/edit/:id', isLoggedIn, hasRole('Admin', 'Operador/Recepción'), reservationController.renderEditReservation);
router.post('/reservations/edit/:id', isLoggedIn, hasRole('Admin', 'Operador/Recepción'), reservationController.updateReservation);

// Eliminar reserva (solo Admin)
router.get('/reservations/delete/:id', isLoggedIn, hasRole('Admin'), reservationController.deleteReservation);

module.exports = router;
