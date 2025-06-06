DROP TABLE IF EXISTS cliente;
CREATE TABLE cliente(
	id_cliente int,
	nombre text,
	apellido text,
	dni int,
	fecha_nacimiento date,
	telefono char(12),
	email text --valido con @ y tal
);

DROP TABLE IF EXISTS sala_cine;
CREATE TABLE sala_cine(
	id_sala int,
	nombre text,
	formato char(10), --2D, 3D, 4D
	nro_filas int,
	nro_butacas_por_fila int,
	capacidad_total int --filas * butacas por fila 
);

DROP TABLE IF EXISTS pelicula;
CREATE TABLE pelicula(
	id_pelicula int,
	titulo text,
	duracion interval,
	director varchar(40),
	origen varchar(60), --pais/es que la produjo
	formato char(10) --2D, 3D, 4D
);
















