-- convención de nombres de variables
-- en Go: cantidadDeProductos
-- en SQL: cantidad_de_productos
create or replace function apertura_funcion(_id_sala int,
	_fecha_hora_inicio timestamp,
	_id_pelicula int) returns int as $$
declare
	v_id_sala int;
	v_fecha_inicio date;
	v_hora_inicio time;
	v_fecha_fin date;
	v_hora_fin time;
	v_id_pelicula int;
	v_butacas_disponibles int;
	
	aux int;
	fecha_hora_fin timestamp;
	duracion_pelicula interval; 
	ret_id_funcion int;

begin
	--Verifico que la sala exista
	select id_sala into v_id_sala from sala_cine where id_sala = _id_sala;
	if not found then
		insert into error (motivo,f_error,operacion) values('?id de sala no valido', now(), 'nueva funcion');
		return -1;
	else
		select (select nro_filas from sala_cine where v_id_sala = id_sala) * (select nro_butacas_por_fila from sala_cine where v_id_sala = id_sala) into v_butacas_disponibles;
	end if;
	
	--Verifico que la pelicula exista
	select id_pelicula into v_id_pelicula from pelicula where id_pelicula = _id_pelicula;
	if not found then
		insert into error (motivo, f_error, operacion) values('?id de pelicula no valido', now(),'nueva funcion');
		return -1;
	else
		if (select formato from sala_cine where v_id_sala = id_sala) != (select formato from pelicula where v_id_pelicula = id_pelicula) then
			insert into error (motivo, f_error, operacion) values('?sala no habilitada para el formato de la pelicula', now(), 'nueva funcion');
			return -1;
		end if;
	
	duracion_pelicula := (select duracion from pelicula where id_pelicula = v_id_pelicula);

	fecha_hora_fin := _fecha_hora_inicio + duracion_pelicula;
	end if;

	--Verifico que no se quiera crear una funcion en el pasado
	if _fecha_hora_inicio < current_date then
		insert into error (motivo, f_error, operacion) values('?no se permite abrir una nueva funcion con retroactividad', now(), 'nueva operacion');
		return -1;
	end if;

	select count(*) into aux from funcion where v_id_sala = id_sala and (
		_fecha_hora_inicio between (fecha_inicio + hora_inicio) and (fecha_fin + hora_fin) or fecha_hora_fin between (fecha_inicio + hora_inicio) and (fecha_fin + hora_fin)
		or (fecha_inicio + hora_inicio) between _fecha_hora_inicio and fecha_hora_fin
	); 
	if aux > 0 then	
		insert into error (motivo, f_error, operacion) values('?no se permite solapar funciones en una sala', now(), 'nueva operacion');
		return -1;
	end if;

--Guardo las fechas y horas
v_fecha_inicio := _fecha_hora_inicio::date;
v_hora_inicio := _fecha_hora_inicio::time;
v_fecha_fin := fecha_hora_fin::date;
v_hora_fin := fecha_hora_fin::time;

insert into funcion (id_sala,fecha_inicio, hora_inicio, fecha_fin, hora_fin, id_pelicula, butacas_disponibles) values(v_id_sala, v_fecha_inicio, v_hora_inicio, v_fecha_fin, v_hora_fin, v_id_pelicula, v_butacas_disponibles) returning id_funcion into ret_id_funcion;

return ret_id_funcion;

end;
$$ language plpgsql;




