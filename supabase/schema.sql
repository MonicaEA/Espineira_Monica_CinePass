CREATE TABLE usuarios (
  id bigint generated always as identity primary key,
  nombre varchar(120) not null check (btrim(nombre)<> ''),
  email varchar(160) not null unique check (btrim(email)<> ''),
  telefono varchar(30),
  password_hash TEXT not null check (btrim(password_hash)<> ''),
  rol varchar(20) not null default 'cliente'
    check (rol in ('cliente', 'admin')),
  fecha_registro timestamptz not null default now()  

);


CREATE TABLE peliculas(
  id bigint generated always as identity primary key,
  titulo varchar(160) not null check (btrim(titulo)<> ''),
  genero varchar (80),
  duracion_min int not null check (duracion_min > 0),
  clasificacion varchar(5) not null 
    check (clasificacion in ('TP', '+7','+12','+16','+18')),
  valoracion numeric(3,1) not null default 0
    check (valoracion >=0 and valoracion <=10),
  activa boolean not null default true    

);


create table sesiones(
  id bigint generated always as identity primary key,
  pelicula_id bigint not null 
    references peliculas(id) on delete cascade,
  sala varchar(80) not null check (btrim(sala)<> ''),
  fecha_hora timestamptz not null,
  precio numeric (8,2) not null check (precio>0),
  capacidad_total int not null check (capacidad_total >0),
  constraint uq_sesiones_sala_fecha unique (sala,fecha_hora)


);



CREATE TABLE reservas (
    id bigint generated always as identity primary key,
    sesion_id bigint not null 
      references sesiones(id) on delete cascade,
    usuario_id bigint not null  
      references usuarios(id) on delete cascade,
    butaca varchar(20) not null check (btrim(butaca)<> ''),  
    importe_total numeric(8,2) not null check (importe_total >=0),
    estado varchar(20) not null default 'confirmada'
      check (estado in ('confirmada', 'cancelada')),
    fecha_reserva timestamptz not null default now()    
);


create unique index uq_reservas_butaca_confirmada
  on reservas (sesion_id, upper(btrim(butaca)))
  where estado = 'confirmada';

create index idx_sesiones_peliculas_id
  on sesiones(pelicula_id);

create index idx_reservas_sesion_estado
  on reservas (sesion_id, estado);

create index idx_reservas_usuario_id
  on reservas (usuario_id);

create index idx_peliculas_filtros
  on peliculas (genero, clasificacion , activa);        