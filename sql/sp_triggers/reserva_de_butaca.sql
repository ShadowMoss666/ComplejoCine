create or replace function reserva_de_butaca(
	id_funcion_a_reservar int, 
	id_cliente_a_reservar int, 
	nro_fila_a_reservar int, 
	nro_butaca_a_reservar int

) returns boolean as $$

declare
	--Datos de la butaca de la función a reservar
	v_id_funcion int;
	v_id_cliente int;
	v_butacas_disponibles int;
	v_nro_fila int;
	v_nro_butaca int;
	v_estado text;

	--Datos de la sala
	v_id_sala int;
	v_nro_filas_sala int;
	v_nro_butacas_por_fila_sala int;
begin

	--Verificación de que exista la funcion a reservar
	select id_funcion,id_sala into v_id_funcion,v_id_sala
	from funcion where id_funcion = id_funcion_a_reservar;
	if not found then
		insert into error (operacion,id_funcion,nro_fila,nro_butaca,id_cliente,f_error,motivo) 
		values('reserva butaca',id_funcion_a_reservar,nro_fila_a_reservar,nro_butaca_a_reservar,id_cliente_a_reservar,now(),'?id de función no válido');
		return false;
	end if;
	
	--Verificación de que exista el cliente que reserva
	select id_cliente into v_id_cliente 
	from cliente where id_cliente = id_cliente_a_reservar;
	if not found then
		insert into error (operacion,id_funcion,nro_fila,nro_butaca,id_cliente,f_error,motivo) 
		values('reserva butaca',id_funcion_a_reservar,nro_fila_a_reservar,nro_butaca_a_reservar,id_cliente_a_reservar,now(),'?id de cliente no válido');
		return false;
	end if;
	
	--Verificación de que haya butacas disponibles
	select butacas_disponibles into v_butacas_disponibles 
	from funcion where id_funcion = v_id_funcion;
	if v_butacas_disponibles = 0 then 
		insert into error (operacion,id_funcion,nro_fila,nro_butaca,id_cliente,f_error,motivo) 
		values('reserva butaca',id_funcion_a_reservar,nro_fila_a_reservar,nro_butaca_a_reservar,id_cliente_a_reservar,now(),'?sala completa para la función.');
		return false;
	end if;
	
	--Verificación de fila y butaca válida
	select nro_filas,nro_butacas_por_fila into v_nro_filas_sala,v_nro_butacas_por_fila_sala
	from sala_cine where id_sala = v_id_sala;
	
	if nro_fila_a_reservar > v_nro_filas_sala or
	 nro_butaca_a_reservar > v_nro_butacas_por_fila_sala or
	 nro_fila_a_reservar < 1 or
	 nro_butaca_a_reservar < 1 then
		insert into error (operacion,id_funcion,nro_fila,nro_butaca,id_cliente,f_error,motivo) 
		values('reserva butaca',id_funcion_a_reservar,nro_fila_a_reservar,nro_butaca_a_reservar,id_cliente_a_reservar,now(),'?no existe número de fila ó butaca');
		return false;
	end if;
	
	v_nro_fila:= nro_fila_a_reservar;
	v_nro_butaca:= nro_butaca_a_reservar;
	
	
	--Verificación de butaca disponible
	select estado into v_estado 
	from butaca_por_funcion where id_funcion = v_id_funcion and nro_fila = v_nro_fila and nro_butaca = nro_butaca;
	if v_estado = 'reservada' or v_estado = 'comprada' then
		insert into error (operacion,id_funcion,nro_fila,nro_butaca,id_cliente,f_error,motivo) 
		values('reserva butaca',id_funcion_a_reservar,nro_fila_a_reservar,nro_butaca_a_reservar,id_cliente_a_reservar,now(),'?butaca no disponible para la función');
		return false;
	end if;

	
	--Reserva de butaca (ya pasó las verificaciones y significa que la butaca se encuentra disponible)
	
	v_butacas_disponibles = v_butacas_disponibles - 1;
	
	if v_estado = 'anulada' then
		update butaca_por_funcion set id_cliente = id_cliente_a_reservar,estado = 'reservada' 
		where nro_fila = v_nro_fila and nro_butaca = v_nro_butaca;
		
		update funcion set butacas_disponibles = v_butacas_disponibles 
		where id_funcion = v_id_funcion;
		
		--Mandar Email
		perform generar_email(v_id_funcion,v_id_cliente,v_nro_fila,v_nro_butaca,'reserva');
		
		return true;
	end if;
	
	insert into butaca_por_funcion values (v_id_funcion,v_nro_fila,v_nro_butaca,id_cliente_a_reservar,'reservada');
	update funcion set butacas_disponibles = v_butacas_disponibles where id_funcion = v_id_funcion;
	
	--Mandar Email
	perform generar_email(v_id_funcion,v_id_cliente,v_nro_fila,v_nro_butaca,'reserva');
	
	return true;

end;
$$ language plpgsql;
