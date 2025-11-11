# 📊 Exposición: Base de Datos - Sistema Hotel California

**Autor:** Ricardo Torrez  
**Fecha:** Noviembre 2025  
**Sistema:** Gestión Hotelera Integral

---

## 📑 Índice

1. [Diseño y Creación de la Base de Datos](#1-diseño-y-creación-de-la-base-de-datos)
2. [Seguridad mediante Usuarios y Permisos](#2-seguridad-mediante-usuarios-y-permisos)
3. [Procedimientos Almacenados](#3-procedimientos-almacenados)
4. [Funciones Definidas por el Usuario](#4-funciones-definidas-por-el-usuario)
5. [Triggers](#5-triggers)
6. [Conclusiones](#6-conclusiones)

---

## 1. Diseño y Creación de la Base de Datos

### 1.1 Estructura General

La base de datos `hotel_db` está diseñada para gestionar todas las operaciones de un hotel, incluyendo usuarios del sistema, habitaciones, clientes, reservas y auditoría.

### 1.2 Diagrama Entidad-Relación

```
┌─────────────┐         ┌──────────────┐         ┌─────────────┐
│   USERS     │         │ RESERVATIONS │         │   CLIENTS   │
├─────────────┤         ├──────────────┤         ├─────────────┤
│ id (PK)     │         │ id (PK)      │         │ id (PK)     │
│ username    │         │ client_id(FK)│◄────────│ cedula      │
│ password    │         │ room_id (FK) │         │ fullname    │
│ fullname    │         │ start_date   │         │ phone       │
│ role        │         │ end_date     │         │ email       │
│ created_at  │         │ total        │         │ created_at  │
└─────────────┘         │ status       │         └─────────────┘
                        │ created_at   │
                        └──────┬───────┘
                               │
                               │
                        ┌──────▼───────┐
                        │    ROOMS     │
                        ├──────────────┤
                        │ id (PK)      │
                        │ number       │
                        │ type         │
                        │ price        │
                        │ status       │
                        │ created_at   │
                        └──────────────┘

                        ┌──────────────┐
                        │  AUDIT_LOG   │
                        ├──────────────┤
                        │ id (PK)      │
                        │ table_name   │
                        │ action       │
                        │ record_id    │
                        │ old_data     │
                        │ new_data     │
                        │ user         │
                        │ timestamp    │
                        └──────────────┘
```

### 1.3 Tablas y sus Relaciones

#### **Tabla: users**
```sql
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(16) NOT NULL UNIQUE,
    password VARCHAR(60) NOT NULL,
    fullname VARCHAR(100) NOT NULL,
    role ENUM('Admin', 'Operador/Recepción', 'Consulta') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

**Propósito:** Almacena usuarios del sistema con diferentes roles de acceso.

**Campos clave:**
- `username`: Identificador único del usuario
- `password`: Hash bcrypt de la contraseña (60 caracteres)
- `role`: Define permisos de acceso

---

#### **Tabla: rooms**
```sql
CREATE TABLE rooms (
    id INT AUTO_INCREMENT PRIMARY KEY,
    number INT NOT NULL UNIQUE,
    type ENUM('Individual', 'Doble', 'Suite', 'Presidencial') NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    status ENUM('DISPONIBLE', 'OCUPADA', 'MANTENIMIENTO') DEFAULT 'DISPONIBLE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

**Propósito:** Inventario de habitaciones del hotel.

**Campos clave:**
- `number`: Número único de habitación
- `type`: Categoría de la habitación
- `status`: Estado actual (se actualiza automáticamente con reservas)

---

#### **Tabla: clients**
```sql
CREATE TABLE clients (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cedula VARCHAR(20) NOT NULL UNIQUE,
    fullname VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

**Propósito:** Registro de clientes del hotel.

**Campos clave:**
- `cedula`: Documento de identidad único
- Información de contacto completa

---

#### **Tabla: reservations**
```sql
CREATE TABLE reservations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    client_id INT NOT NULL,
    room_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    total DECIMAL(10,2) NOT NULL,
    status ENUM('CONFIRMADA', 'CANCELADA', 'CERRADA') DEFAULT 'CONFIRMADA',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (client_id) REFERENCES clients(id),
    FOREIGN KEY (room_id) REFERENCES rooms(id)
);
```

**Propósito:** Gestión de reservas con integridad referencial.

**Relaciones:**
- `client_id` → `clients.id` (Muchas reservas por cliente)
- `room_id` → `rooms.id` (Muchas reservas por habitación)

---

#### **Tabla: audit_log**
```sql
CREATE TABLE audit_log (
    id INT AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(50) NOT NULL,
    action ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    record_id INT NOT NULL,
    old_data TEXT,
    new_data TEXT,
    user VARCHAR(100),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

**Propósito:** Registro de auditoría para trazabilidad.

---

### 1.4 Normalización Aplicada

#### **Primera Forma Normal (1FN)**
✅ Todos los campos contienen valores atómicos  
✅ No hay grupos repetitivos  
✅ Cada columna tiene un tipo de dato específico

#### **Segunda Forma Normal (2FN)**
✅ Cumple 1FN  
✅ Todos los atributos no clave dependen completamente de la clave primaria  
✅ No hay dependencias parciales

**Ejemplo:** En `reservations`, tanto `client_id` como `room_id` dependen completamente de `id` (PK).

#### **Tercera Forma Normal (3FN)**
✅ Cumple 2FN  
✅ No hay dependencias transitivas  
✅ Cada tabla representa una entidad única

**Ejemplo:** La información del cliente está en `clients`, no duplicada en `reservations`.

---

## 2. Seguridad mediante Usuarios y Permisos

### 2.1 Estrategia de Seguridad

La seguridad se implementa en **dos niveles**:

1. **Nivel de Base de Datos:** Usuarios MySQL con permisos específicos
2. **Nivel de Aplicación:** Roles y middleware de autenticación

### 2.2 Usuarios de Base de Datos

#### **Usuario 1: hotel_admin**
```sql
-- Crear usuario administrador
CREATE USER 'hotel_admin'@'localhost' IDENTIFIED BY 'Admin@2024!';

-- Otorgar todos los privilegios
GRANT ALL PRIVILEGES ON hotel_db.* TO 'hotel_admin'@'localhost';

-- Privilegios especiales
GRANT CREATE, DROP, ALTER ON hotel_db.* TO 'hotel_admin'@'localhost';

FLUSH PRIVILEGES;
```

**Justificación:**
- Acceso completo para tareas administrativas
- Puede crear/modificar estructura de tablas
- Gestión de usuarios y procedimientos almacenados

---

#### **Usuario 2: hotel_operator**
```sql
-- Crear usuario operador
CREATE USER 'hotel_operator'@'localhost' IDENTIFIED BY 'Operator@2024!';

-- Permisos de lectura y escritura
GRANT SELECT, INSERT, UPDATE ON hotel_db.clients TO 'hotel_operator'@'localhost';
GRANT SELECT, INSERT, UPDATE ON hotel_db.reservations TO 'hotel_operator'@'localhost';
GRANT SELECT ON hotel_db.rooms TO 'hotel_operator'@'localhost';

-- Ejecutar procedimientos específicos
GRANT EXECUTE ON PROCEDURE hotel_db.sp_create_reservation TO 'hotel_operator'@'localhost';
GRANT EXECUTE ON PROCEDURE hotel_db.sp_update_reservation TO 'hotel_operator'@'localhost';

FLUSH PRIVILEGES;
```

**Justificación:**
- Solo acceso a operaciones diarias (reservas, clientes)
- No puede modificar habitaciones ni usuarios
- No puede eliminar registros (seguridad)

---

#### **Usuario 3: hotel_readonly**
```sql
-- Crear usuario de solo lectura
CREATE USER 'hotel_readonly'@'localhost' IDENTIFIED BY 'ReadOnly@2024!';

-- Solo permisos de lectura
GRANT SELECT ON hotel_db.clients TO 'hotel_readonly'@'localhost';
GRANT SELECT ON hotel_db.reservations TO 'hotel_readonly'@'localhost';
GRANT SELECT ON hotel_db.rooms TO 'hotel_readonly'@'localhost';

-- Acceso a vistas de reportes
GRANT SELECT ON hotel_db.v_reservations_report TO 'hotel_readonly'@'localhost';

FLUSH PRIVILEGES;
```

**Justificación:**
- Para roles de consulta y auditoría
- No puede modificar ningún dato
- Ideal para reportes y análisis

---

### 2.3 Verificación de Permisos

```sql
-- Ver permisos de un usuario
SHOW GRANTS FOR 'hotel_operator'@'localhost';

-- Ver todos los usuarios
SELECT User, Host FROM mysql.user WHERE User LIKE 'hotel%';
```

---

## 3. Procedimientos Almacenados

Los procedimientos almacenados encapsulan lógica de negocio y controlan el acceso a datos.

### 3.1 Procedimiento: Crear Reserva

```sql
DELIMITER //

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
    
    -- Iniciar transacción
    START TRANSACTION;
    
    -- Verificar que la habitación existe y está disponible
    SELECT status INTO v_room_status 
    FROM rooms 
    WHERE id = p_room_id;
    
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
END //

DELIMITER ;
```

**Ventajas:**
- ✅ Validación de datos antes de insertar
- ✅ Prevención de conflictos de reservas
- ✅ Transacciones ACID
- ✅ Actualización automática del estado de habitación

**Uso:**
```sql
CALL sp_create_reservation(1, 101, '2024-12-01', '2024-12-05', 500.00, @res_id, @msg);
SELECT @res_id, @msg;
```

---

### 3.2 Procedimiento: Check-Out

```sql
DELIMITER //

CREATE PROCEDURE sp_checkout_reservation(
    IN p_reservation_id INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_room_id INT;
    DECLARE v_status VARCHAR(20);
    
    START TRANSACTION;
    
    -- Obtener información de la reserva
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
        -- Cerrar la reserva
        UPDATE reservations 
        SET status = 'CERRADA' 
        WHERE id = p_reservation_id;
        
        -- Liberar la habitación
        UPDATE rooms 
        SET status = 'DISPONIBLE' 
        WHERE id = v_room_id;
        
        SET p_message = 'Check-out realizado exitosamente';
        COMMIT;
    END IF;
END //

DELIMITER ;
```

**Uso:**
```sql
CALL sp_checkout_reservation(1, @msg);
SELECT @msg;
```

---

### 3.3 Procedimiento: Reporte de Ocupación

```sql
DELIMITER //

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
        SUM(res.total) AS ingresos_generados,
        AVG(DATEDIFF(res.end_date, res.start_date)) AS promedio_dias
    FROM rooms r
    LEFT JOIN reservations res ON r.id = res.room_id
        AND res.start_date >= p_start_date
        AND res.end_date <= p_end_date
        AND res.status IN ('CONFIRMADA', 'CERRADA')
    GROUP BY r.id, r.number, r.type, r.status
    ORDER BY total_reservas DESC;
END //

DELIMITER ;
```

**Uso:**
```sql
CALL sp_occupancy_report('2024-01-01', '2024-12-31');
```

---

## 4. Funciones Definidas por el Usuario

Las funciones permiten reutilizar lógica y validaciones en consultas y triggers.

### 4.1 Función: Validar Cédula

```sql
DELIMITER //

CREATE FUNCTION fn_validate_cedula(p_cedula VARCHAR(20))
RETURNS BOOLEAN
DETERMINISTIC
BEGIN
    DECLARE v_length INT;
    DECLARE v_is_numeric BOOLEAN;
    
    SET v_length = LENGTH(p_cedula);
    SET v_is_numeric = p_cedula REGEXP '^[0-9]+$';
    
    -- Validar longitud (7-10 dígitos) y que sea numérico
    IF v_length >= 7 AND v_length <= 10 AND v_is_numeric THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END //

DELIMITER ;
```

**Uso en consultas:**
```sql
-- Validar antes de insertar
SELECT fn_validate_cedula('12345678') AS es_valida;

-- Filtrar clientes con cédulas inválidas
SELECT * FROM clients WHERE fn_validate_cedula(cedula) = FALSE;
```

---

### 4.2 Función: Calcular Total de Reserva

```sql
DELIMITER //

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
    
    -- Obtener precio de la habitación
    SELECT price INTO v_price FROM rooms WHERE id = p_room_id;
    
    -- Calcular días de estadía
    SET v_days = DATEDIFF(p_end_date, p_start_date);
    
    -- Calcular total
    SET v_total = v_price * v_days;
    
    RETURN v_total;
END //

DELIMITER ;
```

**Uso:**
```sql
-- Calcular costo antes de crear reserva
SELECT fn_calculate_reservation_total(101, '2024-12-01', '2024-12-05') AS total;
```

---

### 4.3 Función: Obtener Estado de Habitación

```sql
DELIMITER //

CREATE FUNCTION fn_get_room_availability(p_room_id INT, p_date DATE)
RETURNS VARCHAR(20)
READS SQL DATA
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_reserved INT;
    
    -- Verificar estado actual
    SELECT status INTO v_status FROM rooms WHERE id = p_room_id;
    
    -- Verificar si tiene reserva para esa fecha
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
END //

DELIMITER ;
```

**Uso:**
```sql
-- Verificar disponibilidad para una fecha específica
SELECT 
    number,
    type,
    fn_get_room_availability(id, '2024-12-25') AS disponibilidad
FROM rooms;
```

---

### 4.4 Función: Validar Email

```sql
DELIMITER //

CREATE FUNCTION fn_validate_email(p_email VARCHAR(100))
RETURNS BOOLEAN
DETERMINISTIC
BEGIN
    -- Validar formato básico de email
    IF p_email REGEXP '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$' THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END //

DELIMITER ;
```

**Uso:**
```sql
SELECT fn_validate_email('test@hotel.com') AS es_valido;
```

---

## 5. Triggers

Los triggers automatizan validaciones y mantienen la integridad de datos.

### 5.1 Trigger: Auditoría de Usuarios

```sql
DELIMITER //

-- Trigger AFTER INSERT en users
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
END //

-- Trigger AFTER UPDATE en users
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
END //

-- Trigger AFTER DELETE en users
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
END //

DELIMITER ;
```

**Propósito:** Registrar todos los cambios en usuarios para auditoría.

---

### 5.2 Trigger: Validación de Clientes

```sql
DELIMITER //

CREATE TRIGGER trg_clients_before_insert
BEFORE INSERT ON clients
FOR EACH ROW
BEGIN
    -- Validar cédula
    IF fn_validate_cedula(NEW.cedula) = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cédula inválida. Debe tener entre 7 y 10 dígitos numéricos';
    END IF;
    
    -- Validar email
    IF fn_validate_email(NEW.email) = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Email inválido. Formato incorrecto';
    END IF;
    
    -- Validar teléfono (mínimo 7 dígitos)
    IF LENGTH(NEW.phone) < 7 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Teléfono inválido. Debe tener al menos 7 dígitos';
    END IF;
END //

DELIMITER ;
```

**Propósito:** Validar datos antes de insertar clientes.

---

### 5.3 Trigger: Validación de Reservas

```sql
DELIMITER //

CREATE TRIGGER trg_reservations_before_insert
BEFORE INSERT ON reservations
FOR EACH ROW
BEGIN
    DECLARE v_room_status VARCHAR(20);
    
    -- Validar que la fecha de salida sea posterior a la entrada
    IF NEW.end_date <= NEW.start_date THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La fecha de salida debe ser posterior a la fecha de entrada';
    END IF;
    
    -- Validar que el total sea positivo
    IF NEW.total <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El total de la reserva debe ser mayor a cero';
    END IF;
    
    -- Verificar estado de la habitación
    SELECT status INTO v_room_status FROM rooms WHERE id = NEW.room_id;
    
    IF v_room_status = 'MANTENIMIENTO' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede reservar una habitación en mantenimiento';
    END IF;
END //

DELIMITER ;
```

**Propósito:** Validar lógica de negocio en reservas.

---

### 5.4 Trigger: Auditoría de Reservas

```sql
DELIMITER //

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
END //

CREATE TRIGGER trg_reservations_after_update
AFTER UPDATE ON reservations
FOR EACH ROW
BEGIN
    -- Solo registrar si cambió el estado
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
END //

DELIMITER ;
```

**Propósito:** Trazabilidad completa de cambios en reservas.

---

### 5.5 Trigger: Actualización Automática de Habitaciones

```sql
DELIMITER //

CREATE TRIGGER trg_reservations_status_change
AFTER UPDATE ON reservations
FOR EACH ROW
BEGIN
    -- Si la reserva se cancela o cierra, liberar la habitación
    IF NEW.status IN ('CANCELADA', 'CERRADA') AND OLD.status = 'CONFIRMADA' THEN
        UPDATE rooms 
        SET status = 'DISPONIBLE' 
        WHERE id = NEW.room_id;
    END IF;
    
    -- Si la reserva se confirma, ocupar la habitación
    IF NEW.status = 'CONFIRMADA' AND OLD.status != 'CONFIRMADA' THEN
        UPDATE rooms 
        SET status = 'OCUPADA' 
        WHERE id = NEW.room_id;
    END IF;
END //

DELIMITER ;
```

**Propósito:** Sincronizar automáticamente el estado de habitaciones con reservas.

---

## 6. Conclusiones

### 6.1 Logros Alcanzados

✅ **Base de datos normalizada** hasta 3FN  
✅ **Seguridad multinivel** con usuarios y roles específicos  
✅ **Procedimientos almacenados** para operaciones críticas  
✅ **Funciones reutilizables** para validaciones  
✅ **Triggers automáticos** para auditoría e integridad  
✅ **Integridad referencial** con claves foráneas  
✅ **Transacciones ACID** para consistencia  

### 6.2 Beneficios del Diseño

1. **Seguridad:** Control granular de acceso por usuario
2. **Integridad:** Validaciones automáticas en múltiples niveles
3. **Auditoría:** Registro completo de todas las operaciones
4. **Mantenibilidad:** Lógica centralizada en la BD
5. **Performance:** Procedimientos optimizados
6. **Escalabilidad:** Estructura preparada para crecimiento

### 6.3 Mejores Prácticas Aplicadas

- ✅ Uso de ENUM para valores predefinidos
- ✅ Timestamps automáticos para trazabilidad
- ✅ Validaciones en múltiples capas
- ✅ Transacciones para operaciones críticas
- ✅ Índices en claves foráneas
- ✅ Nomenclatura consistente y descriptiva

---

## 📚 Anexos

### Script Completo de Instalación

Ver archivo: `database_complete.sql`

### Comandos de Verificación

```sql
-- Ver estructura de tablas
SHOW TABLES;
DESCRIBE users;
DESCRIBE reservations;

-- Ver procedimientos
SHOW PROCEDURE STATUS WHERE Db = 'hotel_db';

-- Ver funciones
SHOW FUNCTION STATUS WHERE Db = 'hotel_db';

-- Ver triggers
SHOW TRIGGERS FROM hotel_db;

-- Ver usuarios
SELECT User, Host FROM mysql.user WHERE User LIKE 'hotel%';

-- Ver auditoría
SELECT * FROM audit_log ORDER BY timestamp DESC LIMIT 10;
```

---

**Fin del Documento**

*Este documento fue creado como material de apoyo para la exposición del proyecto de Base de Datos.*
