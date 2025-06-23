create or replace function anular_reserva(
	p_id_funcion int,
	p_nro_fila int,
	p_nro_butaca int,
	p_id_cliente int

) return boolean as $$ 

declare

v_count_funcion int;
v_nro_filas int;
v_nro_butacas_por_fila int;
v_estado_actual char(15);
v_id_sala int;
v_id_pelicula int;
v_fecha_inicio timestamp;

begin -- 1. Validar que exista la función

select count(*) into v_count_funcion
from funcion
where id_funcion = p_id_funcion;

if v_count_funcion = 0 then
	insert into
		error (
			operacion,
			id_funcion,
			id_cliente,
			nro_fila,
			nro_butaca,
			f_error,
			motivo
		)
	values
	(
		'anulacion reserva',
		p_id_funcion,
		p_id_cliente,
		p_nro_fila,
		p_nro_butaca,
		now(),
		'id de función no válido'
	);

	return false;
end if;

-- 2. Obtener límites de fila y butaca
select
	f.id_sala,
	f.id_pelicula,
	f.fecha_inicio,
	s.nro_filas,
	s.nro_butacas_por_fila into v_id_sala,
	v_id_pelicula,
	v_fecha_inicio,
	v_nro_filas,
	v_nro_butacas_por_fila
from funcion f, join sala_cine s on s.id_sala = f.id_sala
where f.id_funcion = p_id_funcion

if p_nro_fila < 1
or p_nro_fila > v_nro_filas
or p_nro_butaca < 1
or p_nro_butaca > v_nro_butacas_por_fila then
	insert into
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
	values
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
	return false;
end if;

-- 3. Verificar si la butaca está reservada por ese cliente
select estado into v_estado_actual from butaca_por_funcion
where id_funcion = p_id_funcion	and id_cliente = p_id_cliente and nro_fila = p_nro_fila and nro_butaca = p_nro_butaca;

if not found or v_estado_actual != 'reservada' then
	insert into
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
	values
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
return false;

end if;

-- 4. Actualizar estado a 'anulada'
update butaca_por_funcion
set	estado = 'anulada'
where id_funcion = p_id_funcion	and id_cliente = p_id_cliente and nro_fila = p_nro_fila	and nro_butaca = p_nro_butaca;

-- 5. Aumentar en +1 las butacas disponibles en funcion
update funcion set butacas_disponibles = butacas_disponibles + 1
where id_funcion = p_id_funcion;

return true;

end;

$$ language plpgsql;
