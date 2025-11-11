const express = require('express');
const router = express.Router();
const roomController = require('../controllers/room.controller');
const { isLoggedIn, hasRole } = require('../middlewares/auth');

// Listar habitaciones
router.get('/rooms', isLoggedIn, roomController.listRooms);

// Agregar habitación (solo Admin)
router.get('/rooms/add', isLoggedIn, hasRole('Admin'), roomController.renderAddRoom);
router.post('/rooms/add', isLoggedIn, hasRole('Admin'), roomController.addRoom);

// Editar habitación (solo Admin)
router.get('/rooms/edit/:id', isLoggedIn, hasRole('Admin'), roomController.renderEditRoom);
router.post('/rooms/edit/:id', isLoggedIn, hasRole('Admin'), roomController.updateRoom);

// Eliminar habitación (solo Admin)
router.get('/rooms/delete/:id', isLoggedIn, hasRole('Admin'), roomController.deleteRoom);

module.exports = router;
