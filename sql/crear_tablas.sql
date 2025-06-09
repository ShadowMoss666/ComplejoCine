-- FIXME
-- DROP TABLE IF EXISTS butaca_por_funcion; -- Se elimina primero para evitar error en tiempo de ejecución
-- DROP TABLE IF EXISTS cliente;
DROP TABLE IF EXISTS sala_cine;
DROP TABLE IF EXISTS pelicula;
DROP TABLE IF EXISTS funcion;
DROP TABLE IF EXISTS error;
DROP TABLE IF EXISTS envio_email;
DROP TABLE IF EXISTS datos_de_prueba;
-- volar

CReatE TABLE cliente(
	id_cliente int,
	nombre text,
	apellido text,
	dni int,
	fecha_nacimiento date,
	telefono char(12),
	email text --valido con @ y tal
);

CREATE TABLE sala_cine(
	id_sala int,
	nombre text,
	formato char(10), --2D, 3D, 4D
	nro_filas int,
	nro_butacas_por_fila int,
	capacidad_total int --filas * butacas por fila 
);

CREATE TABLE pelicula(
	id_pelicula int,
	titulo text,
	duracion interval,
	director varchar(40),
	origen varchar(60), --pais/es que la produjo
	formato char(10) --2D, 3D, 4D
);

CREATE TABLE funcion(
	id_funcion int,
	id_sala int,
	fecha_inicio date,
	hora_inicio time,
	fecha_fin date, --considerar duración de la película
	hora_fin time, --considerar duración de la película
	id_pelicula int,
	butacas_disponibles int
);

CREATE TABLE butaca_por_funcion(
	id_funcion int,
	nro_fila int, --entre 1 y sala_de_cine.nro_filas
	nro_butaca int, --entre 1 y sala_de_cine.nro_butacas_por_fila
	id_cliente int,
	estado char(15) --`reservada', `comprada', `anulada'
);

-- agregar tablas error, envio_email, datos_de_prueba (con sus respectivos Drop Table if exists arriba)


CREATE TABLE error(
	id_error: int,
	operacion: char(20),
	--`nueva funcion', `reserva butaca', `compra butaca', `anulacion reserva'
	id_sala: int,
	f_inicio_funcion: timestamp, --fecha y hora de inicio de la función
	id_pelicula: int,
	id_funcion: int,
	nro_fila: int,
	nro_butaca: int,
	id_cliente: int,
	f_error: timestamp,
	motivo: varchar(80)	
);

CREATE TABLE envio_email(
	id_email: int,
	f_generacion: timestamp,
	email_cliente: text,
	asunto: text,
	cuerpo: text,
	f_envio: timestamp,
	estado: char(10) --`pendiente', `enviado'
);

CREATE TABLE datos_de_prueba(
	id_orden: int, --en qué orden se ejecutarán las transacciones
	operacion:char(20),
	--`nueva funcion', `reserva butaca', `compra butaca', `anulacion reserva'
	id_sala: int,
	f_inicio_funcion: timestamp, --fecha y hora de inicio de la función
	id_pelicula: int,
	id_funcion: int,
	nro_fila: int,
	nro_butaca: int,
	id_cliente: int
);
