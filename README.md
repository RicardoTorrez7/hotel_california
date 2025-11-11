# Hotel California - Sistema de Gestión Hotelera

Sistema completo de gestión para hoteles con autenticación, roles y módulos de administración.

## 🚀 Características Implementadas

### ✅ Módulos Funcionales
- **Usuarios**: Crear, editar y gestionar usuarios con roles (Admin, Operador, Consulta)
- **Habitaciones**: CRUD completo de habitaciones con estados (Disponible, Ocupada, Mantenimiento)
- **Clientes**: Gestión completa de clientes del hotel
- **Reservas**: Sistema de reservas con gestión de estados y actualización automática de habitaciones
- **Reportes**: Dashboard con estadísticas en tiempo real
- **Configuración**: Panel de configuración del sistema (solo Admin)

### 👥 Roles y Permisos
- **Admin**: Acceso completo a todas las funcionalidades
- **Operador/Recepción**: Gestión de reservas, clientes y consulta de habitaciones
- **Consulta**: Solo lectura de información

### 🎨 Interfaz
- Diseño moderno con Bootstrap 5
- Tema claro con excelente legibilidad
- Iconos SVG personalizados
- Responsive y mobile-friendly
- Mensajes flash para feedback al usuario

## 📋 Requisitos

- Node.js (v14 o superior)
- MySQL (v5.7 o superior)
- npm

## 🔧 Instalación

1. **Clonar o descargar el proyecto**

2. **Instalar dependencias**
```bash
npm install
```

3. **Configurar base de datos**
```bash
# Crear la base de datos
mysql -u root -p < database.sql

# (Opcional) Insertar usuarios de prueba
mysql -u root -p < seeds.sql
```

4. **Configurar variables de entorno**
Editar el archivo `.env` con tus credenciales:
```
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=tu_password
DB_NAME=hotel_db
PORT=3000
```

5. **Iniciar el servidor**
```bash
npm start
```

6. **Acceder a la aplicación**
Abrir en el navegador: http://localhost:3000

## 🔑 Credenciales de Prueba

Si ejecutaste `seeds.sql`:
- **Admin**: usuario: `admin` / contraseña: `adminpass`
- **Operador**: usuario: `operator` / contraseña: `operatorpass`

## 🔄 Reiniciar el Servidor

**IMPORTANTE**: Después de hacer cambios en el código, debes reiniciar el servidor:

### Opción 1: Detener y reiniciar manualmente
1. En la terminal donde está corriendo, presiona `Ctrl + C`
2. Ejecuta nuevamente: `npm start`

### Opción 2: Usar nodemon (recomendado para desarrollo)
```bash
# Instalar nodemon globalmente
npm install -g nodemon

# Iniciar con nodemon (reinicio automático)
nodemon app.js
```

## 📁 Estructura del Proyecto

```
hotel_california/
├── app.js                 # Archivo principal
├── package.json
├── .env                   # Variables de entorno
├── database.sql           # Esquema de BD
├── seeds.sql             # Datos de prueba
├── public/
│   └── css/
│       └── style.css     # Estilos personalizados
└── src/
    ├── config/           # Configuración (DB, Passport)
    ├── controllers/      # Lógica de negocio
    ├── middlewares/      # Middlewares de autenticación
    ├── models/           # (Vacío - usando queries directas)
    ├── routes/           # Definición de rutas
    └── views/            # Vistas EJS
        ├── auth/
        ├── clients/
        ├── layouts/
        ├── reports/
        ├── reservations/
        ├── rooms/
        ├── settings/
        └── users/
```

## 🛠️ Tecnologías Utilizadas

- **Backend**: Node.js + Express 5
- **Base de Datos**: MySQL2
- **Autenticación**: Passport.js (Local Strategy)
- **Template Engine**: EJS
- **Seguridad**: bcryptjs para hash de contraseñas
- **Frontend**: Bootstrap 5 + CSS personalizado
- **Sesiones**: express-session

## 📝 Funcionalidades por Rol

### Administrador
- ✅ Crear, editar y eliminar usuarios
- ✅ Gestión completa de habitaciones
- ✅ Gestión completa de clientes
- ✅ Gestión completa de reservas
- ✅ Ver reportes y estadísticas
- ✅ Acceder a configuración del sistema

### Operador/Recepción
- ✅ Crear y editar clientes
- ✅ Crear y editar reservas
- ✅ Consultar habitaciones
- ✅ Ver reportes

### Consulta
- ✅ Ver habitaciones (solo lectura)
- ✅ Ver clientes (solo lectura)
- ✅ Ver reservas (solo lectura)
- ✅ Ver reportes

## 🐛 Solución de Problemas

### Error "Cannot GET /ruta"
**Causa**: El servidor no se reinició después de agregar nuevas rutas.
**Solución**: Reinicia el servidor (Ctrl+C y luego `npm start`)

### Error de conexión a la base de datos
**Causa**: Credenciales incorrectas o MySQL no está corriendo.
**Solución**: 
1. Verifica que MySQL esté corriendo
2. Revisa las credenciales en `.env`
3. Asegúrate de que la base de datos `hotel_db` exista

### Página en blanco o error 500
**Causa**: Error en el código o vista faltante.
**Solución**: Revisa la consola del servidor para ver el error específico

## 📄 Licencia

ISC

## 👨‍💻 Autor

Ricardo Torrez
