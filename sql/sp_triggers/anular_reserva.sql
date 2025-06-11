create or replace function anular_reserva(
	p_id_funcion int,
	p_id_cliente int,
	p_nro_fila int,
	p_nro_butaca int
	) returns boolean as $

declare
	v_nro_filas int;
	v_nro_butacas_por_fila int;
	v_id_sala int;
	v_id_sala int;
	v_id_pelicula int;

begin

	return true;
end;

$$ language plpgsql;
