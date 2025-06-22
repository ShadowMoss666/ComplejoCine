create or replace function probar_sistema(
	
) returns void as $$
	
declare

v_operacion text;

v_id_sala int;
v_f_inicio_funcion timestamp;
v_id_pelicula int;

v_id_funcion int;
v_id_cliente int;
v_nro_fila int;
v_nro_butaca int;

begin 
	--Insertamos datos en la tabla "datos_de_prueba"
	insert into datos_de_prueba (id_orden, operacion, id_sala, f_inicio_funcion, id_pelicula) values(1,'nueva funcion', 2, '2025-06-27 15:00', 3);
	insert into datos_de_prueba (id_orden, operacion, id_sala, f_inicio_funcion, id_pelicula) values(2,'nueva funcion', 1, '2025-06-27 14:00', 6);
	insert into datos_de_prueba (id_orden, operacion, id_sala, f_inicio_funcion, id_pelicula) values(3,'nueva funcion', 9, '2025-06-27 15:00', 3);
	insert into datos_de_prueba (id_orden, operacion, id_funcion, nro_fila, nro_butaca, id_cliente) values(4, 'reserva butaca', 1,13,14,15); 
	insert into datos_de_prueba (id_orden, operacion, id_funcion, nro_fila, nro_butaca, id_cliente) values(5, 'reserva butaca', 1,10,5,15); 
	insert into datos_de_prueba (id_orden, operacion, id_funcion, nro_fila, nro_butaca, id_cliente) values(11, 'reserva butaca', 2,18,5,20); 
	insert into datos_de_prueba (id_orden, operacion, id_funcion, nro_fila, nro_butaca, id_cliente) values (6, 'compra de butaca', 1, 13, 14, 15);
	insert into datos_de_prueba (id_orden, operacion, id_funcion, nro_fila, nro_butaca, id_cliente) values (7, 'compra de butaca', 2, 18, 5, 25);
	insert into datos_de_prueba (id_orden, operacion, id_funcion, nro_fila, nro_butaca, id_cliente) values (8, 'compra de butaca', 1, 3, 2, 18);
	
	--Recorremos las filas y ejecutamos la operación correspondiente
	
	for i in 1..11 loop
		select operacion into v_operacion from datos_de_prueba where id_orden = i;
		
		--Apertura de funcion
		if v_operacion = 'nueva funcion' then
			select id_sala, f_inicio_funcion, id_pelicula into v_id_sala,v_f_inicio_funcion,v_id_pelicula
			from datos_de_prueba where id_orden = i;
			perform apertura_funcion(v_id_sala,v_f_inicio_funcion,v_id_pelicula);
		
		--Reserva de butaca
		elseif v_operacion = 'reserva butaca' then
			select id_funcion, id_cliente, nro_fila,nro_butaca into v_id_funcion,v_id_cliente,v_nro_fila,v_nro_butaca
			from datos_de_prueba where id_orden = i;
			perform reserva_de_butaca(v_id_funcion,v_id_cliente,v_nro_fila,v_nro_butaca);
		
		else
			select id_funcion, id_cliente, nro_fila,nro_butaca into v_id_funcion,v_id_cliente,v_nro_fila,v_nro_butaca
			from datos_de_prueba where id_orden = i;
			perform compra_de_butaca(v_id_funcion,v_id_cliente,v_nro_fila,v_nro_butaca);
		
		
		--Compra de butaca 
		elseif v_operacion = 'compra de butaca' then
			select id_funcion, id_cliente, nro_fila,nro_butaca into v_id_funcion,v_id_cliente,v_nro_fila,v_nro_butaca
			from datos_de_prueba where id_orden = i;
			perform compra_de_butaca(v_id_funcion,v_id_cliente,v_nro_fila,v_nro_butaca);	
				
		end if;
		
	end loop;
	
end;


$$ language plpgsql;

