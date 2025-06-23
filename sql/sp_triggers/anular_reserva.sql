create
or replace function anular_reserva(
	p_id_funcion int,
	p_nro_fila int,
	p_nro_butaca int,
	p_id_cliente int

) return boolean as $$ declare v_count_funcion INT;

v_nro_filas INT;

v_nro_butacas_por_fila INT;

v_estado_actual CHAR(15);

v_id_sala INT;

v_id_pelicula INT;

v_fecha_inicio TIMESTAMP;

BEGIN -- 1. Validar que exista la función
SELECT
	COUNT(*) INTO v_count_funcion
FROM
	funcion
WHERE
	id_funcion = p_id_funcion;

IF v_count_funcion = 0 THEN
INSERT INTO
	error (
		operacion,
		id_funcion,
		id_cliente,
		nro_fila,
		nro_butaca,
		f_error,
		motivo
	)
VALUES
	(
		'anulacion reserva',
		p_id_funcion,
		p_id_cliente,
		p_nro_fila,
		p_nro_butaca,
		now(),
		'id de función no válido'
	);

RETURN FALSE;

END IF;

-- 2. Obtener límites de fila y butaca
SELECT
	f.id_sala,
	f.id_pelicula,
	f.fecha_inicio,
	s.nro_filas,
	s.nro_butacas_por_fila INTO v_id_sala,
	v_id_pelicula,
	v_fecha_inicio,
	v_nro_filas,
	v_nro_butacas_por_fila
FROM
	funcion f,
JOIN sala_cine s 
	ON s.id_sala = f.id_sala
WHERE
	f.id_funcion = p_id_funcion

IF p_nro_fila < 1
OR p_nro_fila > v_nro_filas
OR p_nro_butaca < 1
OR p_nro_butaca > v_nro_butacas_por_fila THEN
INSERT INTO
	error (
		operacion,
		id_funcion,
		id_cliente,
		nro_fila,
		nro_butaca,
		f_error,
		motivo,
		id_sala,
		id_pelicula,
		f_inicio_funcion
	)
VALUES
	(
		'anulacion reserva',
		p_id_funcion,
		p_id_cliente,
		p_nro_fila,
		p_nro_butaca,
		now(),
		'no existe número de fila ó butaca',
		v_id_sala,
		v_id_pelicula,
		v_fecha_inicio
	);

RETURN FALSE;

END IF;

-- 3. Verificar si la butaca está reservada por ese cliente
SELECT
	estado INTO v_estado_actual
FROM
	butaca_por_funcion
WHERE
	id_funcion = p_id_funcion
	AND id_cliente = p_id_cliente
	AND nro_fila = p_nro_fila
	AND nro_butaca = p_nro_butaca;

IF NOT FOUND
OR v_estado_actual != 'reservada' THEN
INSERT INTO
	error (
		operacion,
		id_funcion,
		id_cliente,
		nro_fila,
		nro_butaca,
		f_error,
		motivo,
		id_sala,
		id_pelicula,
		f_inicio_funcion
	)
VALUES
	(
		'anulacion reserva.',
		p_id_funcion,
		p_id_cliente,
		p_nro_fila,
		p_nro_butaca,
		now(),
		'butaca no reservada por el cliente.',
		v_id_sala,
		v_id_pelicula,
		v_fecha_inicio
	);

RETURN FALSE;

END IF;

-- 4. Actualizar estado a 'anulada'
UPDATE
	butaca_por_funcion
SET
	estado = 'anulada'
WHERE
	id_funcion = p_id_funcion
	AND id_cliente = p_id_cliente
	AND nro_fila = p_nro_fila
	AND nro_butaca = p_nro_butaca;

-- 5. Aumentar en +1 las butacas disponibles en funcion
UPDATE
	funcion
SET
	butacas_disponibles = butacas_disponibles + 1
WHERE
	id_funcion = p_id_funcion;

RETURN TRUE;

END;

$$ LANGUAGE plpgsql;
