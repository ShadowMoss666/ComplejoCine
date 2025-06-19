drop table if exists cliente;
drop table if exists sala_cine;
drop table if exists pelicula;

drop table if exists butaca_por_funcion;
drop table if exists error;
drop table if exists envio_email;
drop table if exists datos_de_prueba;
drop table if exists funcion;

create table cliente (
	id_cliente int,
	nombre text,
	apellido text,
	dni int,
	fecha_nacimiento date,
	telefono char(12),
	email text --valido con @ y tal
);

create table sala_cine(
	id_sala int,
	nombre text,
	formato char(10), --2D, 3D, 4D
	nro_filas int,
	nro_butacas_por_fila int,
	capacidad_total int --filas * butacas por fila 
);

create table pelicula(
	id_pelicula int,
	titulo text,
	duracion interval,
	director varchar(40),
	origen varchar(60), --pais/es que la produjo
	formato char(10) --2D, 3D, 4D
);

create table funcion(
	id_funcion serial,
	id_sala int,
	fecha_inicio date,
	hora_inicio time,
	fecha_fin date, --considerar duración de la película
	hora_fin time, --considerar duración de la película
	id_pelicula int,
	butacas_disponibles int
);

create table butaca_por_funcion(
	id_funcion int,
	nro_fila int, --entre 1 y sala_de_cine.nro_filas
	nro_butaca int, --entre 1 y sala_de_cine.nro_butacas_por_fila
	id_cliente int,
	estado char(15) --`reservada', `comprada', `anulada'
);

create table error(
	id_error serial, --serial me permite que los valores se agreguen secuencialmente, empezando desde 1, pero sigue siendo un int
	operacion char(20),
	--`nueva funcion', `reserva butaca', `compra butaca', `anulacion reserva'
	id_sala int,
	f_inicio_funcion timestamp, --fecha y hora de inicio de la función
	id_pelicula int,
	id_funcion int,
	nro_fila int,
	nro_butaca int,
	id_cliente int,
	f_error timestamp,
	motivo varchar(80)	
);

create table envio_email(
	id_email serial,
	f_generacion timestamp,
	email_cliente text,
	asunto text,
	cuerpo text,
	f_envio timestamp,
	estado char(10) --`pendiente', `enviado'
);

create table datos_de_prueba(
	id_orden int, --en qué orden se ejecutarán las transacciones
	operacion char(20),
	--`nueva funcion', `reserva butaca', `compra butaca', `anulacion reserva'
	id_sala int,
	f_inicio_funcion timestamp, --fecha y hora de inicio de la función
	id_pelicula int,
	id_funcion int,
	nro_fila int,
	nro_butaca int,
	id_cliente int
);
