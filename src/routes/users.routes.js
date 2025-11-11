const express = require('express');
const router = express.Router();
const userController = require('../controllers/user.controller');
const { isLoggedIn, hasRole } = require('../middlewares/auth');

router.get('/users/add', isLoggedIn, hasRole('Admin'), userController.renderAddUser);
router.post('/users/add', isLoggedIn, hasRole('Admin'), userController.addUser);

module.exports = router;