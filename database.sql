CREATE DATABASE hotel_db;

USE hotel_db;

CREATE TABLE users (
    id INT(11) NOT NULL AUTO_INCREMENT,
    username VARCHAR(16) NOT NULL,
    password VARCHAR(60) NOT NULL,
    fullname VARCHAR(100) NOT NULL,
    role ENUM('Admin', 'Operador/Recepción', 'Consulta') NOT NULL,
    PRIMARY KEY (id)
);

CREATE TABLE rooms (
    id INT(11) NOT NULL AUTO_INCREMENT,
    number INT(11) NOT NULL,
    type VARCHAR(50) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    status ENUM('DISPONIBLE', 'OCUPADA', 'MANTENIMIENTO') NOT NULL,
    PRIMARY KEY (id)
);

CREATE TABLE clients (
    id INT(11) NOT NULL AUTO_INCREMENT,
    cedula VARCHAR(20) NOT NULL,
    fullname VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL,
    PRIMARY KEY (id)
);

CREATE TABLE reservations (
    id INT(11) NOT NULL AUTO_INCREMENT,
    client_id INT(11) NOT NULL,
    room_id INT(11) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    total DECIMAL(10, 2) NOT NULL,
    status ENUM('CONFIRMADA', 'CANCELADA', 'CERRADA') NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (client_id) REFERENCES clients(id),
    FOREIGN KEY (room_id) REFERENCES rooms(id)
);

CREATE TABLE audit_log (
    id INT(11) NOT NULL AUTO_INCREMENT,
    user_id INT(11) NOT NULL,
    action VARCHAR(255) NOT NULL,
    timestamp TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    FOREIGN KEY (user_id) REFERENCES users(id)
);
