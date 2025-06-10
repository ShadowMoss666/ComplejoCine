create or replace function aperturaFuncion(id_sala_funcion int, fecha_inicio date, hora_inicio time, id_pelicula int) returns int as $$
declare
	resultado record;
begin 
	select * into resultado from sala_cine where id_sala = id_sala_funcion;
	if not found then
		raise 'el id sala % es invalido', id_sala_funcion;
	end if;
end;
$$ language plpgsql;


--esto es algo muy basico para darme una idea de como hacer stored procedures
