--reserva de butaca: se deberá proveer la lógica que permita reservar una butaca de una función
--para une cliente. Se debe recibir un id de función, un id de cliente, un número de fila y un
--número de butaca, y retornar true si se logra marcar la butaca como reservada, ó false en
--caso contrario. El procedimiento deberá validar los siguientes elementos antes de confirmar la
--reserva:

-- 		– Que el id de función exista. En caso de que no se cumpla, se debe cargar un error con el
--		mensaje ?id de función no válido.

-- 		– Que tanto el número de fila como el número de butaca se encuentren dentro del rango válido
--		para la sala asignada a la función. En caso de que no se cumpla, se debe cargar un error con
--		el mensaje ?no existe número de fila ó butaca.

--		– Que la función tenga butacas disponibles. En caso de que no se cumpla, se debe cargar un
--		error con el mensaje ?sala completa para la función.

--		– Que el número de fila y butaca no esté reservada ó comprada. En caso de que no se cumpla,
--		se debe cargar un error con el mensaje ?butaca no disponible para la función.

--Si las validaciones pasan correctamente, se deberá insertar un registro con los valores recibidos
--en la tabla butaca_por_funcion (o actualizarlo, si existía previamente con el estado anulada),
--grabando el estado como reservada.

--Además, se deberá restar una de las butacas disponibles del registro correspondiente en la tabla
--funcion.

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
	v_estado char;

	--Datos de la sala(no sé si es necesario guardarlos)
	v_nro_filas_sala int;
	v_nro_butacas_por_fila_sala int;
begin

	--Verificación de que exista la funcion a reservar
	select id_funcion into v_id_funcion from funcion where id_funcion = id_funcion_a_reservar;
	if not found then
		insert into error (motivo,operacion,f_error) values('?id de función no válido','reserva butaca', now());
		return false;
	end if;
	
	--Verificación de que exista el cliente que reserva
	select id_cliente into v_id_cliente from cliente where id_cliente = id_cliente_a_reservar;
	if not found then
		insert into error (motivo,operacion,f_error) values('?id de cliente no válido','reserva butaca', now());
		return false;
	end if;
	
	--Verificación de que haya butacas disponibles
	select butacas_disponibles into v_butacas_disponibles from funcion where id_funcion = v_id_funcion;
	if v_butacas_disponibles = 0 then 
		insert into error (motivo,operacion,f_error) values('?sala completa para la función','reserva butaca', now());
		return false;
	end if;
	
	--Verificación de fila y butaca válida
	select nro_filas,nro_butacas_por_fila into v_nro_filas_sala,v_nro_butacas_por_fila_sala from funcion,sala_cine where funcion.id_sala = sala_cine.id_sala;
	
	--DUDA: No sé si es necesario guardar nro_filas y nro_butacas_por_fila en una variable,
	--según la seccion 41.5.2 y 41.5.3 de la documentación entendí que no: puedo usar perform pero no entendí cómo
	
	if nro_fila_a_reservar > v_nro_filas_sala or
	 nro_butaca_a_reservar > v_nro_butacas_por_fila_sala or
	 nro_fila_a_reservar < 0 or
	 nro_butaca_a_reservar < 0 then
		insert into error (motivo,operacion,f_error) values('?no existe número de fila ó butaca','reserva butaca', now());
		return false;
	end if;
	
	v_nro_fila:= nro_fila_a_reservar;
	v_nro_butaca:= nro_butaca_a_reservar;
	
	
	--Verificación de butaca disponible
	select estado into v_estado from butaca_por_funcion where nro_fila = v_nro_fila and nro_butaca = nro_butaca;
	if v_estado = 'reservada' or v_estado = 'comprada' then
		insert into error (motivo,operacion,f_error) values('?butaca no disponible para la función','reserva butaca', now());
		return false;
	end if;

	
	--Reserva de butaca (ya pasó las verificaciones y significa que la butaca se encuentra disponible)
	
	v_butacas_disponibles = v_butacas_disponibles - 1;
	
	if v_estado = 'anulada' then
		--tengo que ver si puedo refactorizar!
		update butaca_por_funcion set id_cliente = id_cliente_a_reservar where nro_fila = v_nro_fila and nro_butaca = v_nro_butaca;
		update butaca_por_funcion set estado = 'reservada' where nro_fila = v_nro_fila and nro_butaca = v_nro_butaca;
		update funcion set butacas_disponibles = v_butacas_disponibles where id_funcion = v_id_funcion;
		--FALTARIA MANDAR MAIL!
		
		return true;
	end if;
	
	insert into butaca_por_funcion values (v_id_funcion,v_nro_fila,v_nro_butaca,id_cliente_a_reservar,'reservada');
	update funcion set butacas_disponibles = v_butacas_disponibles where id_funcion = v_id_funcion;
	--FALTARIA MANDAR MAIL!
	
	return true;

end;
$$ language plpgsql;
