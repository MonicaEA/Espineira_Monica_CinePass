
# Fase 1 - Actividad 2 - Diagrama UML

## Actores
- **Cliente (`cliente`):** Usuario final del cine que puede autorregistrarse, iniciar sesión (`email` y contraseña cifrada), actualizar o eliminar sus propios datos, buscar películas y sesiones, aplicar filtros opcionales, realizar reservas de butacas y consultar o cancelar sus propias reservas.
- **Administrador (`admin`):** Personal de gestión que inicia sesión con su cuenta para acceder a la información global del sistema, registrar y gestionar usuarios (tanto clientes como administradores), realizar el CRUD de películas y sesiones, consultar/cancelar/eliminar cualquier reserva y consultar las estadísticas del cine.
> Por seguridad, las cuentas de tipo `admin` solo pueden ser dadas de alta por otro administrador desde la gestión de usuarios (`UC6`) y no mediante autorregistro (`UC1`). En las operaciones de eliminación se aplica `ON DELETE CASCADE` con aviso previo de confirmación en la aplicación.

## Diagrama UML de casos de uso

```mermaid
flowchart LR
    Cliente["Cliente"]
    Admin["Administrador"]

    subgraph CinePass["CinePass"]
        UC1(["Registrarse"])
        UC2(["Actualizar / Eliminar Datos"])
        UC3(["Buscar películas y ver sesiones"])
        UC4(["Realizar reserva de butaca"])
        UC5(["Consultar / Cancelar sus reservas"])

        UC6(["Gestionar usuarios(cliente/admin)"])
        UC7(["Gestionar películas (CRUD)"])
        UC8(["Gestionar sesiones (CRUD)"])
        UC9(["Consultar estadísticas"])

        UC10(["Verificar disponibilidad de butaca"])
        UC11(["Calcular importe total"])
        UC12(["Aplicar filtros avanzados"])
    end

    %% Acciones del cliente, alta , consulta , busqueda y edicion, respetando sus permisos

    Cliente ---> UC1
    Cliente ---> UC2
    Cliente ---> UC3 
    Cliente ---> UC4
    Cliente ---> UC5

    %% Acciones del admin, CRUD completo, consulta general, estadísticas...
    Admin ---> UC3
    Admin ---> UC5
    Admin ---> UC6
    Admin ---> UC7
    Admin ---> UC8
    Admin ---> UC9

    %% Relaciones include y extends. Al realizar una reserva el sistema comprueba si esta libre y calcula importe(include). 
    %% extends , al aplicar filtros puede buscar películas y sesiones.

    UC4 -.->|"include"| UC10
    UC4 -.->|"include"| UC11
    UC12 -.->|"extend"| UC3
```

## Justificación de las relaciones UML y permisos
- **`include` (obligatorias):**
  - *Realizar reserva de butaca* (`UC4`) → *Verificar disponibilidad de butaca* (`UC10`): comprueba que la butaca siga libre entre reservas `confirmada` (índice único parcial en PostgreSQL) y que no se supere `capacidad_total` de la sesión, evitando duplicidades y sobreventa.
  - *Realizar reserva de butaca* (`UC4`) → *Calcular importe total* (`UC11`): obtiene automáticamente el importe a partir del `precio` de la sesión (sin valores negativos; sincronizado si el administrador edita dicho precio).
- **`extend` (opcional):**
  - *Aplicar filtros avanzados* (`UC12`) → *Buscar películas y ver sesiones* (`UC3`): amplía de forma opcional la búsqueda básica cuando el usuario necesita acotar resultados (género, clasificación, estado, sala o fecha).
- **Aclaración sobre `UC5` y `UC13`:**
  - En `UC5`, el `Cliente` únicamente consulta y cancela sus propias reservas (conservando el registro como `cancelada` y liberando la butaca), mientras que el `Administrador` puede consultar, cancelar y eliminar cualquier reserva.
  - En `UC13`, ambos perfiles validan sus credenciales (`email` y contraseña contra `password_hash`) antes de acceder a las operaciones protegidas según su rol.


## Nota adicional:
Es la primera vez que utilizo **Mermaid** para crear un diagrama UML. He elegido probarlo y aprender su sintaxis para integrarlo como código directamente dentro del repositorio de GitHub.
