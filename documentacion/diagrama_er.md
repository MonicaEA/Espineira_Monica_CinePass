# Diagrama Entidad-Relación (ER) — CinePass

Modelo de datos relacional alineado con los requisitos de la Fase 1 y preparado para su implementación en PostgreSQL (Supabase).


## Diagrama ER (Mermaid)

```mermaid
erDiagram
    PELICULAS ||--o{ SESIONES : "se programa en"
    SESIONES ||--o{ RESERVAS : "tiene"
    USUARIOS ||--o{ RESERVAS : "realiza"

    USUARIOS {
        bigint id PK
        varchar nombre "NOT NULL"
        varchar email UK "NOT NULL, unico"
        varchar telefono
        text password_hash "NOT NULL"
        varchar rol "cliente o admin"
        timestamptz fecha_registro "DEFAULT now"
    }

    PELICULAS {
        bigint id PK
        varchar titulo "NOT NULL"
        varchar genero
        int duracion_min "CHECK positivo"
        varchar clasificacion "TP, +7, +12, +16, +18"
        numeric valoracion "CHECK 0 a 10"
        boolean activa "DEFAULT true"
    }

    SESIONES {
        bigint id PK
        bigint pelicula_id FK "ON DELETE CASCADE"
        varchar sala "UNIQUE sala y fecha_hora"
        timestamptz fecha_hora "UNIQUE sala y fecha_hora"
        numeric precio "CHECK positivo"
        int capacidad_total "CHECK positivo"
    }

    RESERVAS {
        bigint id PK
        bigint sesion_id FK "ON DELETE CASCADE"
        bigint usuario_id FK "ON DELETE CASCADE"
        varchar butaca "UNIQUE parcial confirmada"
        numeric importe_total "CHECK mayor o igual a 0"
        varchar estado "confirmada o cancelada"
        timestamptz fecha_reserva "DEFAULT now"
    }
    ```

    ## Cardinalidades y restricciones técnicas

| Elemento | Regla / Restricción en PostgreSQL | Motivo |
| :--- | :--- | :--- |
| **`PELICULAS` → `SESIONES`** | `1:N` (`pelicula_id` obligatorio, `ON DELETE CASCADE`) | Toda sesión pertenece a una película; una película nueva puede empezar sin sesiones. |
| **`SESIONES` → `RESERVAS`** | `1:N` (`sesion_id` obligatorio, `ON DELETE CASCADE`) | Toda reserva corresponde a una sesión válida; una sesión puede no tener reservas todavía. |
| **`USUARIOS` → `RESERVAS`** | `1:N` (`usuario_id` obligatorio, `ON DELETE CASCADE`) | Toda reserva pertenece a un usuario existente; un usuario puede no haber reservado aún. |
| **Butaca exclusiva (`RESERVAS`)** | Índice único parcial: `(sesion_id, butaca) WHERE estado = 'confirmada'` | Impide duplicar una butaca activa y la libera al cancelar conservando el histórico. |
| **Horario por sala (`SESIONES`)** | `UNIQUE (sala, fecha_hora)` | Evita dos sesiones simultáneas en la misma sala a la misma fecha y hora exacta. |
| **Acceso y seguridad (`USUARIOS`)** | `email` único (`UNIQUE`) y `password_hash` cifrado | Impide cuentas duplicadas y evita almacenar contraseñas en texto plano. |
| **Importe y estadísticas (`RESERVAS`)** | `importe_total >= 0`, sincronizado con `sesiones.precio`; solo `confirmada` suma en ocupación e ingresos | Mantiene el importe alineado si el admin edita el precio y refleja solo reservas activas en caja y aforo. |
| **Aforo (`SESIONES` / `RESERVAS`)** | Validación en Dart contra `capacidad_total` (butaca de texto libre no vacía) | Controla que las reservas `confirmada` no superen la capacidad de la sala. |