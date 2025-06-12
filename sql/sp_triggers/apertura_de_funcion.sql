create or replace function aperturaFuncion(_id_sala int,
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
begin
	--Verifico que la sala exista
	select id_sala into v_id_sala from sala_cine where id_sala = _id_sala;
	if not found then
		insert into error (motivo,f_error) values('?id de sala no valido', now());
		return -1;
	end if;
	
	--Verifico que la pelicula exista
	select id_pelicula into v_id_pelicula from pelicula where id_pelicula = _id_pelicula;
	if not found then
		insert into error (motivo, f_error) values('?id de pelicula no valido', now());
		return -1;
	end if;

	--Verifico que no se quiera crear una funcion en el pasado
	if _fecha_hora_inicio < current_date then
		insert into error (motivo, f_error) values('?no se permite abrir una nueva funcion con retroactividad', now());
		return -1;
	end if;

end;
$$ language plpgsql;



