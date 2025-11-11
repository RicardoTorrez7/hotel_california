const express = require('express');
const router = express.Router();
const clientController = require('../controllers/client.controller');
const { isLoggedIn, hasRole } = require('../middlewares/auth');

// Listar clientes (Admin y Operador)
router.get('/clients', isLoggedIn, hasRole('Admin', 'Operador/Recepción'), clientController.listClients);

// Agregar cliente (Admin y Operador)
router.get('/clients/add', isLoggedIn, hasRole('Admin', 'Operador/Recepción'), clientController.renderAddClient);
router.post('/clients/add', isLoggedIn, hasRole('Admin', 'Operador/Recepción'), clientController.addClient);

// Editar cliente (Admin y Operador)
router.get('/clients/edit/:id', isLoggedIn, hasRole('Admin', 'Operador/Recepción'), clientController.renderEditClient);
router.post('/clients/edit/:id', isLoggedIn, hasRole('Admin', 'Operador/Recepción'), clientController.updateClient);

// Eliminar cliente (solo Admin)
router.get('/clients/delete/:id', isLoggedIn, hasRole('Admin'), clientController.deleteClient);

module.exports = router;
