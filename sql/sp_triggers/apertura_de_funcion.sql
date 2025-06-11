create or replace function aperturaFuncion(id_sala_funcion int, fecha_inicio date, hora_inicio time, id_pelicula int) returns int as $$
declare
	id_salas sala_cine.id_sala%type;
	
begin 
	select id_sala into id_salas from sala_cine where id_sala = id_sala_funcion;
	if not found then
	--agrego el error a la tabla error
		insert into error (motivo,f_error) values('?id de sala no valido', now());
		return -1;
	end if;
	return -1;
end;
$$ language plpgsql;


--esto es algo muy basico para darme una idea de como hacer stored procedures
