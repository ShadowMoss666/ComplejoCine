create or replace function compra_de_butaca(
	id_funcion_a_comprar int, 
	id_cliente_a_comprar int, 
	nro_fila_a_comprar int, 
	nro_butaca_a_comprar int

) returns boolean as $$		--Inputs

	
declare		--Variables
	v_id_funcion int;
	v_id_cliente int;
	v_butacas_disponibles int;
	v_nro_fila int;
	v_nro_butaca int;
	v_estado text;

	--Datos de la sala
	v_nro_filas_sala int;
	v_nro_butacas_por_fila_sala int;


begin 
	
	--Verificación de que el id de función exista
	select id_funcion into v_id_funcion		--buscamos la id ingresada y la guardamos
	from funcion where id_funcion = id_funcion_a_comprar;
	if not found then		--si no la encuentra guardamos el error
		insert into error (operacion,id_funcion,nro_fila,nro_butaca,id_cliente,f_error,motivo) 
		values('compra de butaca',id_funcion_a_comprar,nro_fila_a_comprar,nro_butaca_a_comprar,id_cliente_a_comprar,now(),'?id de función no válido');
		return false;
	end if;
	
	--Verificación de que exista el cliente que compra (verificacion que no estaba en las consignas)
	select id_cliente into v_id_cliente 	--buscamos la id ingresada y la guardamos
	from cliente where id_cliente = id_cliente_a_comprar;
	if not found then		--si no la encuentra guardamos el error
		insert into error (operacion,id_funcion,nro_fila,nro_butaca,id_cliente,f_error,motivo) 
		values('compra de butaca',id_funcion_a_comprar,nro_fila_a_comprar,nro_butaca_a_comprar,id_cliente_a_comprar,now(),'?id de cliente no válido');
		return false;
	end if;
	
	
	--Verificación de que haya butacas disponibles
	select butacas_disponibles into v_butacas_disponibles 
	from funcion where id_funcion = v_id_funcion;
	if v_butacas_disponibles = 0 then 
		insert into error (operacion,id_funcion,nro_fila,nro_butaca,id_cliente,f_error,motivo) 
		values('compra de butaca',id_funcion_a_reservar,nro_fila_a_reservar,nro_butaca_a_reservar,id_cliente_a_reservar,now(),'?sala completa para la función.');
		return false;
	end if;
	
	--Verificación de que fila y butaca se encuentren dentro del rango válido
	select nro_filas,nro_butacas_por_fila into v_nro_filas_sala,v_nro_butacas_por_fila_sala 
	from funcion,sala_cine where funcion.id_sala = sala_cine.id_sala;
	
	if nro_fila_a_comprar > v_nro_filas_sala or		--tinen que estar dentro del rango
	 nro_butaca_a_comprar > v_nro_butacas_por_fila_sala or
	 nro_fila_a_comprar < 1 or		--no pueden ser numeros negativos o 0
	 nro_butaca_a_comprar < 1 then
		insert into error (operacion,id_funcion,nro_fila,nro_butaca,id_cliente,f_error,motivo) 
		values('compra de butaca',id_funcion_a_comprar,nro_fila_a_comprar,nro_butaca_a_comprar,id_cliente_a_comprar,now(),'?no existe número de fila ó butaca');
		return false;
	end if;
	
	v_nro_fila:= nro_fila_a_comprar;	--guardamos las variables
	v_nro_butaca:= nro_butaca_a_comprar;


	--Verificación de butaca ocupada por otre cliente
	select estado into v_estado 
	from butaca_por_funcion where nro_fila = v_nro_fila and nro_butaca = nro_butaca;
	if v_estado = 'reservada' or v_estado = 'comprada' then		--si ya esta ocupada o reservada guardamos el error
		insert into error (operacion,id_funcion,nro_fila,nro_butaca,id_cliente,f_error,motivo) 
		values('compra de butaca',id_funcion_a_comprar,nro_fila_a_comprar,nro_butaca_a_comprar,id_cliente_a_comprar,now(),'?butaca ocupada por otre cliente');
		return false;
	end if;



	--Compra de butaca 
	--(ya pasó las verificaciones y significa que la butaca se encuentra disponible)
	
	if v_estado = 'reservada' then	--solo se puede comprar si esta reservada por el mismo cliente
		if (select id_cliente from butaca_por_funcion	--si el cliente es el mismo
			where id_funcion = v_id_funcion 
			and nro_fila = v_nro_fila 
			and nro_butaca = v_nro_butaca) = id_cliente_a_comprar then	
			update butaca_por_funcion --lo ponemos como comprada
			set estado = 'comprada' 
			where id_funcion = v_id_funcion and nro_fila = v_nro_fila and nro_butaca = v_nro_butaca;

			--((No se resta butaca disponible porque ya estaba reservada))
			
			perform generar_email(v_id_funcion, id_cliente_a_comprar, v_nro_fila, v_nro_butaca, 'comprada');

			return true;
			
		else	--si esta reservada por otro cliente no se puede comprar
			insert into error(motivo, operacion, f_error) values ('Butaca reservada por otre cliente', 'compra de butaca', now());
			return false;
			
		end if;
		
		
	else
		if v_estado = 'anulada' then		--si esta anulada la compra y restamos 1
			update butaca_por_funcion 
			set id_cliente = id_cliente_a_comprar,estado = 'comprada' 
			where id_funcion = v_id_funcion and nro_fila = v_nro_fila and nro_butaca = v_nro_butaca;
			
			v_butacas_disponibles := v_butacas_disponibles - 1;
			update funcion set butacas_disponibles = v_butacas_disponibles 
			where id_funcion = v_id_funcion;
			
			--Mandar Email
			perform generar_email(v_id_funcion,v_id_cliente,v_nro_fila,v_nro_butaca,'comprada');
			
			return true;
		end if;
		
	end if;
	
	--si no estaba reservada ni anulada, ponemos la butaca como comprada
	v_butacas_disponibles := v_butacas_disponibles - 1;
	
	insert into butaca_por_funcion values (v_id_funcion,v_nro_fila,v_nro_butaca,id_cliente_a_comprar,'comprada');
	update funcion set butacas_disponibles = v_butacas_disponibles where id_funcion = v_id_funcion;
	
	
	--Mandar Email
	perform generar_email(v_id_funcion,v_id_cliente,v_nro_fila,v_nro_butaca,'comprada');
	
	return true;










	
end;


$$ language plpgsql;



