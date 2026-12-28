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
