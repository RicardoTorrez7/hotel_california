-- ============================================
-- HOTEL CALIFORNIA - BASE DE DATOS COMPLETA
-- Sistema de Gestión Hotelera
-- Autor: Ricardo Torrez
-- Fecha: Noviembre 2025
-- ============================================

-- Crear base de datos
DROP DATABASE IF EXISTS hotel_db;
CREATE DATABASE hotel_db;
USE hotel_db;

-- ============================================
-- 1. CREACIÓN DE TABLAS
-- ============================================

-- Tabla de usuarios del sistema
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(16) NOT NULL UNIQUE,
    password VARCHAR(60) NOT NULL,
    fullname VARCHAR(100) NOT NULL,
    role ENUM('Admin', 'Operador/Recepción', 'Consulta') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_username (username),
    INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabla de habitaciones
CREATE TABLE rooms (
    id INT AUTO_INCREMENT PRIMARY KEY,
    number INT NOT NULL UNIQUE,
    type ENUM('Individual', 'Doble', 'Suite', 'Presidencial') NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    status ENUM('DISPONIBLE', 'OCUPADA', 'MANTENIMIENTO') DEFAULT 'DISPONIBLE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_status (status),
    INDEX idx_number (number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabla de clientes
CREATE TABLE clients (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cedula VARCHAR(20) NOT NULL UNIQUE,
    fullname VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_cedula (cedula),
    INDEX idx_fullname (fullname)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabla de reservas
CREATE TABLE reservations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    client_id INT NOT NULL,
    room_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    total DECIMAL(10,2) NOT NULL,
    status ENUM('CONFIRMADA', 'CANCELADA', 'CERRADA') DEFAULT 'CONFIRMADA',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE RESTRICT,
    FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE RESTRICT,
    INDEX idx_status (status),
    INDEX idx_dates (start_date, end_date),
    INDEX idx_client (client_id),
    INDEX idx_room (room_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabla de auditoría
CREATE TABLE audit_log (
    id INT AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(50) NOT NULL,
    action ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    record_id INT NOT NULL,
    old_data TEXT,
    new_data TEXT,
    user VARCHAR(100),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_table_action (table_name, action),
    INDEX idx_timestamp (timestamp)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- 2. USUARIOS Y PERMISOS DE BASE DE DATOS
-- ============================================

-- Usuario Administrador
DROP USER IF EXISTS 'hotel_admin'@'localhost';
CREATE USER 'hotel_admin'@'localhost' IDENTIFIED BY 'Admin@2024!';
GRANT ALL PRIVILEGES ON hotel_db.* TO 'hotel_admin'@'localhost';
GRANT CREATE, DROP, ALTER ON hotel_db.* TO 'hotel_admin'@'localhost';

-- Usuario Operador
DROP USER IF EXISTS 'hotel_operator'@'localhost';
CREATE USER 'hotel_operator'@'localhost' IDENTIFIED BY 'Operator@2024!';
GRANT SELECT, INSERT, UPDATE ON hotel_db.clients TO 'hotel_operator'@'localhost';
GRANT SELECT, INSERT, UPDATE ON hotel_db.reservations TO 'hotel_operator'@'localhost';
GRANT SELECT ON hotel_db.rooms TO 'hotel_operator'@'localhost';

-- Usuario Solo Lectura
DROP USER IF EXISTS 'hotel_readonly'@'localhost';
CREATE USER 'hotel_readonly'@'localhost' IDENTIFIED BY 'ReadOnly@2024!';
GRANT SELECT ON hotel_db.* TO 'hotel_readonly'@'localhost';

FLUSH PRIVILEGES;

-- ============================================
-- 3. FUNCIONES DEFINIDAS POR EL USUARIO
-- ============================================

DELIMITER //

-- Función: Validar Cédula
DROP FUNCTION IF EXISTS fn_validate_cedula//
CREATE FUNCTION fn_validate_cedula(p_cedula VARCHAR(20))
RETURNS BOOLEAN
DETERMINISTIC
BEGIN
    DECLARE v_length INT;
    DECLARE v_is_numeric BOOLEAN;
    
    SET v_length = LENGTH(p_cedula);
    SET v_is_numeric = p_cedula REGEXP '^[0-9]+$';
    
    IF v_length >= 7 AND v_length <= 10 AND v_is_numeric THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END//

-- Función: Validar Email
DROP FUNCTION IF EXISTS fn_validate_email//
CREATE FUNCTION fn_validate_email(p_email VARCHAR(100))
RETURNS BOOLEAN
DETERMINISTIC
BEGIN
    IF p_email REGEXP '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$' THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END//

-- Función: Calcular Total de Reserva
DROP FUNCTION IF EXISTS fn_calculate_reservation_total//
CREATE FUNCTION fn_calculate_reservation_total(
    p_room_id INT,
    p_start_date DATE,
    p_end_date DATE
)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_days INT;
    DECLARE v_total DECIMAL(10,2);
    
    SELECT price INTO v_price FROM rooms WHERE id = p_room_id;
    SET v_days = DATEDIFF(p_end_date, p_start_date);
    SET v_total = v_price * v_days;
    
    RETURN v_total;
END//

-- Función: Obtener Disponibilidad de Habitación
DROP FUNCTION IF EXISTS fn_get_room_availability//
CREATE FUNCTION fn_get_room_availability(p_room_id INT, p_date DATE)
RETURNS VARCHAR(20)
READS SQL DATA
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_reserved INT;
    
    SELECT status INTO v_status FROM rooms WHERE id = p_room_id;
    
    SELECT COUNT(*) INTO v_reserved
    FROM reservations
    WHERE room_id = p_room_id
    AND p_date BETWEEN start_date AND end_date
    AND status = 'CONFIRMADA';
    
    IF v_reserved > 0 THEN
        RETURN 'RESERVADA';
    ELSE
        RETURN v_status;
    END IF;
END//

DELIMITER ;

-- ============================================
-- 4. PROCEDIMIENTOS ALMACENADOS
-- ============================================

DELIMITER //

-- Procedimiento: Crear Reserva
DROP PROCEDURE IF EXISTS sp_create_reservation//
CREATE PROCEDURE sp_create_reservation(
    IN p_client_id INT,
    IN p_room_id INT,
    IN p_start_date DATE,
    IN p_end_date DATE,
    IN p_total DECIMAL(10,2),
    OUT p_reservation_id INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_room_status VARCHAR(20);
    DECLARE v_existing_reservations INT;
    
    START TRANSACTION;
    
    -- Verificar que la habitación existe y está disponible
    SELECT status INTO v_room_status FROM rooms WHERE id = p_room_id;
    
    IF v_room_status IS NULL THEN
        SET p_message = 'Error: La habitación no existe';
        SET p_reservation_id = 0;
        ROLLBACK;
    ELSEIF v_room_status != 'DISPONIBLE' THEN
        SET p_message = 'Error: La habitación no está disponible';
        SET p_reservation_id = 0;
        ROLLBACK;
    ELSE
        -- Verificar conflictos de fechas
        SELECT COUNT(*) INTO v_existing_reservations
        FROM reservations
        WHERE room_id = p_room_id
        AND status = 'CONFIRMADA'
        AND (
            (p_start_date BETWEEN start_date AND end_date)
            OR (p_end_date BETWEEN start_date AND end_date)
            OR (start_date BETWEEN p_start_date AND p_end_date)
        );
        
        IF v_existing_reservations > 0 THEN
            SET p_message = 'Error: Ya existe una reserva en esas fechas';
            SET p_reservation_id = 0;
            ROLLBACK;
        ELSE
            -- Crear la reserva
            INSERT INTO reservations (client_id, room_id, start_date, end_date, total, status)
            VALUES (p_client_id, p_room_id, p_start_date, p_end_date, p_total, 'CONFIRMADA');
            
            SET p_reservation_id = LAST_INSERT_ID();
            
            -- Actualizar estado de la habitación
            UPDATE rooms SET status = 'OCUPADA' WHERE id = p_room_id;
            
            SET p_message = 'Reserva creada exitosamente';
            COMMIT;
        END IF;
    END IF;
END//

-- Procedimiento: Check-Out
DROP PROCEDURE IF EXISTS sp_checkout_reservation//
CREATE PROCEDURE sp_checkout_reservation(
    IN p_reservation_id INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_room_id INT;
    DECLARE v_status VARCHAR(20);
    
    START TRANSACTION;
    
    SELECT room_id, status INTO v_room_id, v_status
    FROM reservations
    WHERE id = p_reservation_id;
    
    IF v_status IS NULL THEN
        SET p_message = 'Error: Reserva no encontrada';
        ROLLBACK;
    ELSEIF v_status != 'CONFIRMADA' THEN
        SET p_message = 'Error: La reserva no está activa';
        ROLLBACK;
    ELSE
        UPDATE reservations SET status = 'CERRADA' WHERE id = p_reservation_id;
        UPDATE rooms SET status = 'DISPONIBLE' WHERE id = v_room_id;
        
        SET p_message = 'Check-out realizado exitosamente';
        COMMIT;
    END IF;
END//

-- Procedimiento: Cancelar Reserva
DROP PROCEDURE IF EXISTS sp_cancel_reservation//
CREATE PROCEDURE sp_cancel_reservation(
    IN p_reservation_id INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_room_id INT;
    DECLARE v_status VARCHAR(20);
    
    START TRANSACTION;
    
    SELECT room_id, status INTO v_room_id, v_status
    FROM reservations
    WHERE id = p_reservation_id;
    
    IF v_status IS NULL THEN
        SET p_message = 'Error: Reserva no encontrada';
        ROLLBACK;
    ELSEIF v_status != 'CONFIRMADA' THEN
        SET p_message = 'Error: La reserva ya fue procesada';
        ROLLBACK;
    ELSE
        UPDATE reservations SET status = 'CANCELADA' WHERE id = p_reservation_id;
        UPDATE rooms SET status = 'DISPONIBLE' WHERE id = v_room_id;
        
        SET p_message = 'Reserva cancelada exitosamente';
        COMMIT;
    END IF;
END//

-- Procedimiento: Reporte de Ocupación
DROP PROCEDURE IF EXISTS sp_occupancy_report//
CREATE PROCEDURE sp_occupancy_report(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT 
        r.number AS habitacion,
        r.type AS tipo,
        r.status AS estado_actual,
        COUNT(res.id) AS total_reservas,
        COALESCE(SUM(res.total), 0) AS ingresos_generados,
        COALESCE(AVG(DATEDIFF(res.end_date, res.start_date)), 0) AS promedio_dias
    FROM rooms r
    LEFT JOIN reservations res ON r.id = res.room_id
        AND res.start_date >= p_start_date
        AND res.end_date <= p_end_date
        AND res.status IN ('CONFIRMADA', 'CERRADA')
    GROUP BY r.id, r.number, r.type, r.status
    ORDER BY total_reservas DESC;
END//

-- Procedimiento: Reporte de Ingresos
DROP PROCEDURE IF EXISTS sp_revenue_report//
CREATE PROCEDURE sp_revenue_report(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT 
        DATE_FORMAT(r.start_date, '%Y-%m') AS mes,
        COUNT(r.id) AS total_reservas,
        SUM(r.total) AS ingresos_totales,
        AVG(r.total) AS ingreso_promedio,
        rm.type AS tipo_habitacion
    FROM reservations r
    JOIN rooms rm ON r.room_id = rm.id
    WHERE r.start_date >= p_start_date
    AND r.end_date <= p_end_date
    AND r.status IN ('CONFIRMADA', 'CERRADA')
    GROUP BY DATE_FORMAT(r.start_date, '%Y-%m'), rm.type
    ORDER BY mes DESC, ingresos_totales DESC;
END//

DELIMITER ;

-- ============================================
-- 5. TRIGGERS
-- ============================================

DELIMITER //

-- ===== TRIGGERS PARA USERS =====

DROP TRIGGER IF EXISTS trg_users_after_insert//
CREATE TRIGGER trg_users_after_insert
AFTER INSERT ON users
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, action, record_id, new_data, user)
    VALUES (
        'users',
        'INSERT',
        NEW.id,
        CONCAT('username:', NEW.username, ', role:', NEW.role, ', fullname:', NEW.fullname),
        NEW.username
    );
END//

DROP TRIGGER IF EXISTS trg_users_after_update//
CREATE TRIGGER trg_users_after_update
AFTER UPDATE ON users
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, action, record_id, old_data, new_data, user)
    VALUES (
        'users',
        'UPDATE',
        NEW.id,
        CONCAT('role:', OLD.role, ', fullname:', OLD.fullname),
        CONCAT('role:', NEW.role, ', fullname:', NEW.fullname),
        NEW.username
    );
END//

DROP TRIGGER IF EXISTS trg_users_after_delete//
CREATE TRIGGER trg_users_after_delete
AFTER DELETE ON users
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, action, record_id, old_data, user)
    VALUES (
        'users',
        'DELETE',
        OLD.id,
        CONCAT('username:', OLD.username, ', role:', OLD.role),
        CURRENT_USER()
    );
END//

-- ===== TRIGGERS PARA CLIENTS =====

DROP TRIGGER IF EXISTS trg_clients_before_insert//
CREATE TRIGGER trg_clients_before_insert
BEFORE INSERT ON clients
FOR EACH ROW
BEGIN
    IF fn_validate_cedula(NEW.cedula) = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cédula inválida. Debe tener entre 7 y 10 dígitos numéricos';
    END IF;
    
    IF fn_validate_email(NEW.email) = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Email inválido. Formato incorrecto';
    END IF;
    
    IF LENGTH(NEW.phone) < 7 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Teléfono inválido. Debe tener al menos 7 dígitos';
    END IF;
END//

DROP TRIGGER IF EXISTS trg_clients_after_insert//
CREATE TRIGGER trg_clients_after_insert
AFTER INSERT ON clients
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, action, record_id, new_data, user)
    VALUES (
        'clients',
        'INSERT',
        NEW.id,
        CONCAT('cedula:', NEW.cedula, ', fullname:', NEW.fullname, ', email:', NEW.email),
        CURRENT_USER()
    );
END//

-- ===== TRIGGERS PARA RESERVATIONS =====

DROP TRIGGER IF EXISTS trg_reservations_before_insert//
CREATE TRIGGER trg_reservations_before_insert
BEFORE INSERT ON reservations
FOR EACH ROW
BEGIN
    DECLARE v_room_status VARCHAR(20);
    
    IF NEW.end_date <= NEW.start_date THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La fecha de salida debe ser posterior a la fecha de entrada';
    END IF;
    
    IF NEW.total <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El total de la reserva debe ser mayor a cero';
    END IF;
    
    SELECT status INTO v_room_status FROM rooms WHERE id = NEW.room_id;
    
    IF v_room_status = 'MANTENIMIENTO' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede reservar una habitación en mantenimiento';
    END IF;
END//

DROP TRIGGER IF EXISTS trg_reservations_after_insert//
CREATE TRIGGER trg_reservations_after_insert
AFTER INSERT ON reservations
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, action, record_id, new_data, user)
    VALUES (
        'reservations',
        'INSERT',
        NEW.id,
        CONCAT('client_id:', NEW.client_id, ', room_id:', NEW.room_id, 
               ', dates:', NEW.start_date, ' to ', NEW.end_date, 
               ', total:', NEW.total, ', status:', NEW.status),
        CURRENT_USER()
    );
END//

DROP TRIGGER IF EXISTS trg_reservations_after_update//
CREATE TRIGGER trg_reservations_after_update
AFTER UPDATE ON reservations
FOR EACH ROW
BEGIN
    IF OLD.status != NEW.status THEN
        INSERT INTO audit_log (table_name, action, record_id, old_data, new_data, user)
        VALUES (
            'reservations',
            'UPDATE',
            NEW.id,
            CONCAT('status:', OLD.status),
            CONCAT('status:', NEW.status),
            CURRENT_USER()
        );
    END IF;
END//

DROP TRIGGER IF EXISTS trg_reservations_status_change//
CREATE TRIGGER trg_reservations_status_change
AFTER UPDATE ON reservations
FOR EACH ROW
BEGIN
    IF NEW.status IN ('CANCELADA', 'CERRADA') AND OLD.status = 'CONFIRMADA' THEN
        UPDATE rooms SET status = 'DISPONIBLE' WHERE id = NEW.room_id;
    END IF;
    
    IF NEW.status = 'CONFIRMADA' AND OLD.status != 'CONFIRMADA' THEN
        UPDATE rooms SET status = 'OCUPADA' WHERE id = NEW.room_id;
    END IF;
END//

-- ===== TRIGGERS PARA ROOMS =====

DROP TRIGGER IF EXISTS trg_rooms_after_update//
CREATE TRIGGER trg_rooms_after_update
AFTER UPDATE ON rooms
FOR EACH ROW
BEGIN
    IF OLD.status != NEW.status THEN
        INSERT INTO audit_log (table_name, action, record_id, old_data, new_data, user)
        VALUES (
            'rooms',
            'UPDATE',
            NEW.id,
            CONCAT('number:', OLD.number, ', status:', OLD.status, ', price:', OLD.price),
            CONCAT('number:', NEW.number, ', status:', NEW.status, ', price:', NEW.price),
            CURRENT_USER()
        );
    END IF;
END//

DELIMITER ;

-- ============================================
-- 6. VISTAS
-- ============================================

-- Vista: Reservas con información completa
CREATE OR REPLACE VIEW v_reservations_report AS
SELECT 
    r.id,
    r.start_date,
    r.end_date,
    r.total,
    r.status,
    c.fullname AS client_name,
    c.cedula AS client_cedula,
    c.phone AS client_phone,
    rm.number AS room_number,
    rm.type AS room_type,
    rm.price AS room_price,
    DATEDIFF(r.end_date, r.start_date) AS days_stayed
FROM reservations r
JOIN clients c ON r.client_id = c.id
JOIN rooms rm ON r.room_id = rm.id;

-- Vista: Estadísticas generales
CREATE OR REPLACE VIEW v_general_stats AS
SELECT 
    (SELECT COUNT(*) FROM rooms) AS total_rooms,
    (SELECT COUNT(*) FROM rooms WHERE status = 'DISPONIBLE') AS available_rooms,
    (SELECT COUNT(*) FROM rooms WHERE status = 'OCUPADA') AS occupied_rooms,
    (SELECT COUNT(*) FROM clients) AS total_clients,
    (SELECT COUNT(*) FROM reservations WHERE status = 'CONFIRMADA') AS active_reservations,
    (SELECT COALESCE(SUM(total), 0) FROM reservations WHERE status = 'CERRADA') AS total_revenue;

-- ============================================
-- 7. DATOS DE PRUEBA
-- ============================================

-- Insertar habitaciones de ejemplo
INSERT INTO rooms (number, type, price, status) VALUES
(101, 'Individual', 150.00, 'DISPONIBLE'),
(102, 'Individual', 150.00, 'DISPONIBLE'),
(201, 'Doble', 250.00, 'DISPONIBLE'),
(202, 'Doble', 250.00, 'DISPONIBLE'),
(301, 'Suite', 450.00, 'DISPONIBLE'),
(401, 'Presidencial', 800.00, 'DISPONIBLE');

-- Insertar clientes de ejemplo
INSERT INTO clients (cedula, fullname, phone, email) VALUES
('12345678', 'Juan Pérez García', '70123456', 'juan.perez@email.com'),
('87654321', 'María López Rodríguez', '71234567', 'maria.lopez@email.com'),
('11223344', 'Carlos Mendoza Silva', '72345678', 'carlos.mendoza@email.com');

-- ============================================
-- 8. COMANDOS DE VERIFICACIÓN
-- ============================================

-- Verificar tablas creadas
SELECT 'TABLAS CREADAS:' AS info;
SHOW TABLES;

-- Verificar funciones
SELECT 'FUNCIONES CREADAS:' AS info;
SHOW FUNCTION STATUS WHERE Db = 'hotel_db';

-- Verificar procedimientos
SELECT 'PROCEDIMIENTOS CREADOS:' AS info;
SHOW PROCEDURE STATUS WHERE Db = 'hotel_db';

-- Verificar triggers
SELECT 'TRIGGERS CREADOS:' AS info;
SHOW TRIGGERS FROM hotel_db;

-- Verificar vistas
SELECT 'VISTAS CREADAS:' AS info;
SHOW FULL TABLES WHERE Table_type = 'VIEW';

-- Verificar usuarios
SELECT 'USUARIOS CREADOS:' AS info;
SELECT User, Host FROM mysql.user WHERE User LIKE 'hotel%';

-- Estadísticas generales
SELECT 'ESTADÍSTICAS GENERALES:' AS info;
SELECT * FROM v_general_stats;

-- ============================================
-- FIN DEL SCRIPT
-- ============================================

SELECT '✅ Base de datos creada exitosamente' AS resultado;
SELECT '📊 Tablas: 5 | Funciones: 4 | Procedimientos: 5 | Triggers: 11' AS resumen;
