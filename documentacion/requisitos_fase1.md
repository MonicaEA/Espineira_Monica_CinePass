# Fase 1: Análisis y planificación — CinePass

## 1. Descripción general
- **Nombre:** CinePass.
- **Finalidad:** Sistema de gestión integral para un cine que permite administrar el catálogo de películas, la programación de sesiones (salas, horarios, precios y aforo), los usuarios (clientes y administradores) y las reservas de entradas, conectando una aplicación de consola en Dart con una base de datos PostgreSQL en Supabase y un prototipo UX/UI en Figma.
- **Público objetivo:** Dos perfiles diferenciados gestionados mediante el rol de usuario en la base de datos:
  - **Cliente (`cliente`):** Usuario final que puede registrarse, actualizar o eliminar sus propios datos, buscar películas, ver sesiones, reservar butacas exclusivas y consultar o cancelar sus propias reservas.
  - **Administrador (`admin`):** Personal del cine que puede consultar todo lo anterior y, además, registrar nuevos usuarios (tanto clientes como administradores), crear, modificar y eliminar películas, programar sesiones y gestionar todo lo relacionado con el funcionamiento del cine y sus estadísticas.
- **Problema que resuelve:** Evita la sobreventa y la duplicidad de butacas en una misma sesión, centraliza la información en la nube en tiempo real, evita la duplicidad de datos de usuarios y automatiza el cálculo de ocupación e ingresos frente a una gestión manual propensa a errores.

### Perfiles y permisos
- **Cliente (`cliente`):**
  - Registrarse en la base de datos (alta de su cuenta).
  - Actualizar y eliminar sus propios datos.
  - Usar el buscador y los filtros para ver películas y sesiones disponibles.
  - Realizar reservas eligiendo butaca exclusiva.
  - Consultar (y cancelar) sus propias reservas.
- **Administrador (`admin`):**
  - Consultar toda la información del sistema (usuarios, películas, sesiones y reservas).
  - Registrar, editar y eliminar usuarios (tanto de tipo `cliente` como `admin`).
  - Crear, modificar y eliminar películas.
  - Programar, modificar y eliminar sesiones.
  - Gestionar todas las reservas (incluyendo cancelaciones y eliminaciones).
  - Consultar estadísticas globales (reservas, ocupación e ingresos).

## 2. Funcionalidades (Requisitos Funcionales)
- **Alta (CREATE):** Registro de nuevos usuarios (`cliente` o `admin`), alta de películas, programación de sesiones asociadas a una película y creación de reservas de entradas vinculadas a un usuario y a una sesión.
- **Consulta (READ):** Listado completo de registros de cada entidad y consulta en detalle por identificador (ID). En el caso de `cliente`, acceso a la cartelera, sesiones y sus propias reservas.
- **Búsqueda:** Buscar películas por título (coincidencia parcial o exacta, sin distinguir mayúsculas/minúsculas) y localizar usuarios por nombre o correo electrónico.
- **Edición (UPDATE):**
  - *Cliente:* Modificar sus propios datos de perfil.
  - *Administrador:* Modificar cualquier usuario (nombre, email, teléfono o rol), película (título, género, duración, clasificación, valoración o estado activa/inactiva), sesión (precio, sala, fecha/hora, capacidad) o el estado de una reserva (`confirmada` / `cancelada`).
- **Eliminación (DELETE):**
  - *Cliente:* Darse de baja eliminando su propia cuenta de la base de datos.
  - *Administrador:* Eliminar usuarios (clientes o administradores), películas, sesiones o reservas obsoletas o erróneas manteniendo la integridad referencial.
- **Filtrado:**
  - *Usuarios:* Filtrar por rol (`cliente` / `admin`).
  - *Películas:* Filtrar por género (ej. Drama, Ciencia Ficción, Animación, Acción), por clasificación de edad (`TP`, `+7`, `+12`, `+16`, `+18`) o por estado (`activa` / `inactiva`).
  - *Sesiones:* Filtrar por fecha, por sala (`Sala 1 IMAX`, `Sala 2 Atmos`, etc.) o por película concreta.
  - *Reservas:* Filtrar por estado (`confirmada` / `cancelada`), por sesión o por usuario.
  - *Filtros combinados:* Permitir combinar varios criterios a la vez (por ejemplo: películas de un género concreto, activas y con valoración mínima).
- **Ordenación:** Ordenar películas por valoración o duración, usuarios por fecha de registro o nombre, y sesiones por fecha/hora o precio, tanto en orden ascendente (`ASC`) como descendente (`DESC`).
- **Estadísticas (calculadas con datos reales de Supabase):**
  - Número total de reservas confirmadas y canceladas.
  - Porcentaje de ocupación por sesión y ocupación global del cine.
  - Ingresos totales recaudados (por sesión, por película y globales).
- **Gestión de relaciones:** Asociar obligatoriamente cada sesión a una película existente (relación `1:N`), cada reserva a una sesión válida (`1:N`) y cada reserva a un usuario existente (`1:N`), con borrado en cascada (`ON DELETE CASCADE`) y control real de disponibilidad de butacas activas y aforo.

## 3. Datos principales
- **Usuarios:** `id`, `nombre`, `email`, `telefono`, `password_hash`, `rol` (`cliente` / `admin`), `fecha_registro`.
- **Películas:** `id`, `titulo`, `genero`, `duracion_min`, `clasificacion`, `valoracion`, `activa`.
- **Sesiones:** `id`, `pelicula_id`, `sala`, `fecha_hora`, `precio`, `capacidad_total`.
- **Reservas:** `id`, `sesion_id`, `usuario_id`, `butaca`, `importe_total`, `estado`, `fecha_reserva`.

## 4. Reglas de negocio
1. No puede registrarse un usuario sin nombre o sin correo electrónico, y el `email` debe ser único (`UNIQUE`) y la contraseña debe almacenarse cifrada (`password_hash`, nunca en texto plano).
2. Solo se admiten roles de usuario válidos (`cliente` o `admin`). El inicio de sesión valida `email` y contraseña contra `password_hash`, y solo un `admin` puede dar de alta nuevas cuentas `admin`.
3. Un cliente solo puede modificar o eliminar sus propios datos y consultar o cancelar sus propias reservas; la gestión global corresponde al rol `admin`.
4. No se puede registrar una película sin título, ni con duración menor o igual a 0 minutos.
5. Solo se admiten clasificaciones por edades válidas (`TP`, `+7`, `+12`, `+16`, `+18`) y valoraciones entre 0 y 10.
6. Toda sesión debe estar vinculada a una película existente, tener un precio mayor que 0 y una capacidad de sala positiva.
7. No pueden existir dos sesiones simultáneas en la misma sala a la misma fecha y hora.
8. Toda reserva debe estar asociada a un usuario existente (`usuario_id`) y a una sesión válida (`sesion_id`).
9. **Exclusividad de butaca:** No se puede reservar la misma butaca dos veces en la misma sesión.
10. El importe total de la reserva se corresponde con el precio de la sesión y no puede ser negativo.
11. Una reserva solo puede tener un estado válido (`confirmada` o `cancelada`).
12. **Eliminación en cascada con aviso:** Las claves foráneas usan `ON DELETE CASCADE` (borrar una película elimina sus sesiones y reservas; borrar una sesión o un usuario elimina sus reservas). Antes de ejecutar un borrado, la aplicación solicita confirmación explícita advirtiendo del impacto en los datos asociados y en las estadísticas.
13. **Búsquedas sin resultados:** Cuando una búsqueda o un filtro no devuelva coincidencias, el sistema debe mostrar un mensaje informativo sin bloquear ni cerrar la aplicación.

