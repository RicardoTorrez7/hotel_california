-- Use the hotel_db database
USE hotel_db;

-- Insert an admin user with real bcrypt hash for 'adminpass'
INSERT INTO users (username, password, fullname, role) 
VALUES ('admin', '$2b$10$DjV9mWTfzVQj.F9IMrSlzemfvZg9IVTqGYsoJL7YEuXHBM3Y8sy86', 'Admin User', 'Admin');

-- Insert an operator user with real bcrypt hash for 'operatorpass'
INSERT INTO users (username, password, fullname, role)
VALUES ('operator', '$2b$10$0mSkzpD5eP8YhWQom4LqRue7Z7QJZQsL09qRXad5UK0p7ynVAOic6', 'Operator User', 'Operador/Recepción');
