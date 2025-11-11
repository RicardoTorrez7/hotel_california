## Desarrolla una aplicación web desde cero para la gestión de un hotel utilizando Node.js, Express, EJS para las vistas y MySQL como base de datos. La aplicación debe estar bien estructurada y cumplir con todos los requisitos de un documento dado que describe la funcionalidad necesaria para la gestión de clientes, habitaciones y reservas. Además, asegúrate de que el diseño sea claro y funcional.

Rol	Acceso	Para quién es
Admin	Control total (CRUD + gestión de usuarios + reportes)	Gerencia / Dueño
Operador/Recepción	Registrar clientes, reservas y actualizar estados	Recepción / Atención
Consulta	Solo ver información	Auditoría / Supervisión
1) Flujo de Trabajo por Usuario
A) ADMIN

Objetivo: Administra toda la operación.

Acciones principales:

Login → Panel Admin.

Gestión de Usuarios del Sistema

Crear / bloquear operadores.

Asignar roles.

Gestión de Habitaciones

Crear habitaciones.

Editar precio, tipo y estado.

Poner en mantenimiento.

Gestión de Clientes

Ver historial de reservas de cada cliente.

Gestión de Reservas

Confirmar / Cancelar / Cerrar reservas.

Reportes

Ocupación por fecha.

Reservas activas vs finalizadas.

Ganancia por rango de fechas.

Auditoría

Ver bitácora de cambios (quién hizo qué y cuándo).

Flujo:

Login → Dashboard →
   [Usuarios] / [Habitaciones] / [Clientes] / [Reservas] / [Reportes] / [Auditoría]

B) OPERADOR (Recepción)

Objetivo: Atender huéspedes.

Acciones principales:

Login → Panel Operador.

Registrar Cliente

Validar cédula.

Buscar habitación disponible según fechas.

Crear Reserva

Fechas → Calcular total automáticamente.

Confirmar llegada

Si huésped llegó → Habitación pasa a OCUPADA.

Registrar salida

Cambia reserva a CERRADA.

Habitación vuelve a DISPONIBLE.

Flujo:

Login → Panel → Registrar Cliente → Buscar Habitación → Crear Reserva → Confirmar Llegada → Registrar Salida

C) CONSULTA (Solo lectura)

Objetivo: Supervisión / Verificación / Auditoría.

Acciones principales (solo ver, sin modificar):

Ver habitaciones y estados.

Ver reservas activas.

Ver reporte de ocupación.

Ver bitácora.

Flujo:

Login → Panel Consulta → Listados (No botones de acción)

2) Funcionalidades Específicas por Módulo
Clientes
Acción	Rol	Descripción
Registrar cliente	Operador / Admin	Usa función validar_cedula()
Editar datos cliente	Admin	Operador NO puede modificar cédula
Ver historial reservas	Admin / Consulta	Vista detallada
Habitaciones
Acción	Rol	Descripción
Crear habitación	Admin	Número único
Cambiar estado	Admin	DISPONIBLE / OCUPADA / MANTENIMIENTO
Ver habitaciones	Todos	Operador usa esto para disponibilidad
Reservaciones
Acción	Rol	Descripción
Crear reserva	Operador / Admin	Valida choque de fechas
Confirmar reserva	Operador / Admin	Cambia estado habitación
Cancelar reserva	Admin	Genera registro en bitácora
Finalizar (Check-out)	Operador / Admin	Cambia estado habitación a DISPONIBLE
Bitácora / Auditoría

Cada reserva creada/actualizada genera registro.

Solo Admin y Consulta pueden ver esta tabla.

3) Arquitectura de Carpetas (Node + Express + EJS)
hotel-app/
 ├─ src/
 │   ├─ config/
 │   │   └─ db.js
 │   ├─ controllers/
 │   │   ├─ auth.controller.js
 │   │   ├─ cliente.controller.js
 │   │   ├─ habitacion.controller.js
 │   │   └─ reserva.controller.js
 │   ├─ models/
 │   │   └─ (consultas SQL separadas por módulo)
 │   ├─ routes/
 │   │   ├─ auth.routes.js
 │   │   ├─ cliente.routes.js
 │   │   ├─ habitacion.routes.js
 │   │   └─ reserva.routes.js
 │   ├─ views/
 │   │   ├─ layouts/
 │   │   ├─ clientes/
 │   │   ├─ habitaciones/
 │   │   └─ reservas/
 │   └─ middlewares/
 │       └─ authRole.js
 ├─ public/
 │   └─ css / js / img
 └─ app.js