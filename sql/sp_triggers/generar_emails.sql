create or replace function generar_email(
	p_id_funcion int,
	p_id_cliente int,
	p_nro_fila int,
	p_nro_butaca int,
	p_operacion text -- 'reserva' - 'compra' - 'anulacion'
	) returns void as $$

declare 
	v_email text;
	v_nombre_cliente text;
	v_nombre_sala text;
	v_titulo_pelicula text;
	v_formato_pelicula text;
	v_fecha date;
	v_hora time;
	v_asunto text;
	v_cuerpo text;

begin
	-- cl = cliente
	-- sa = sala
	-- pe = pelicula
	-- fu = funcion
	-- (Obtenemos los datos necesarios para el envio de email)
	select cl.email, cl.nombre, sa.nombre, pe.titulo, pe.formato, fu.fecha_inicio, fu.hora_inicio
	into v_email, v_nombre_cliente, v_nombre_sala, v_titulo_pelicula, v_formato_pelicula, v_fecha, v_hora
	from cliente cl, butaca_por_funcion b, funcion fu, sala_cine sa, pelicula pe
	where cl.id_cliente = b.id_cliente
	and fu.id_funcion = b.id_funcion
	and sa.id_sala = fu.id_sala
	and pe.id_pelicula = fu.id_pelicula
	and cl.id_cliente = p_id_cliente
	and b.id_funcion = p_id_funcion
	and b.nro_fila = p_nro_fila
	and b.nro_butaca = p_nro_butaca;

	if v_email is null then
		raise notice 'No existe registro para funciòn %, cliente %, fila %, butaca %',
					p_id_funcion, p_id_cliente, p_nro_fila, p_nro_butaca;
		return;
	end if;

-- CONSTRUIMOS EL ASUNTO DEL EMAIL
	if p_operacion = 'reserva' then
		v_asunto := 'Jardines de Noviembre - reserva de butaca';
	elseif p_operacion = 'compra' then
		v_asunto := 'Jardines de Noviembre - compra de butaca';
	elseif p_operacion = 'anulacion' then
		v_asunto := 'Jardines de Noviembre - anulación de reserva';
	else
		raise notice 'operacion no valida!';
		return;
	end if;

-- CONSTRUIMOS EL CUERPO DEL EMAIL
	v_cuerpo := 'Estimade ' || v_nombre_cliente || ', su ' || p_operacion || ' fue registrada.' ||
		E'\nSala: ' || v_nombre_sala ||
		E'\nPelìcula: ' || v_titulo_pelicula ||
		E'\nFormato: ' || v_formato_pelicula ||
		E'\nFecha: ' || v_fecha ||
		E'\nHora: ' || v_hora ||
		E'\nFila: ' || p_nro_fila || ', Butaca: ' || p_nro_butaca;

-- INSERTAMOS EL EMAIL PENDIENTE EN LA TABLA envio_email
	insert into envio_email (f_generacion, email_cliente, asunto, cuerpo, f_envio, estado)
	-- f_generacion, email_cliente, asunto, cuerpo, f_envio, estado
	values ( now(), v_email, v_asunto, v_cuerpo, NULL, 'pendiente' );
end;

$$ language plpgsql;
