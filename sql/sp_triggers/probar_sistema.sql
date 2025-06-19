create or replace function probar_sistema(
	
) returns void as $$
	
declare

begin 
	perform apertura_funcion(2,'2025-06-27 15:00',3);
	insert into datos_de_prueba (id_orden, operacion, id_sala, f_inicio_funcion, id_pelicula) values(1,'nueva funcion', 2, '2025-06-27 15:00', 3);

	perform apertura_funcion(1,'2025-06-27 14:00',6);
	insert into datos_de_prueba (id_orden, operacion, id_sala, f_inicio_funcion, id_pelicula) values(2,'nueva funcion', 1, '2025-06-27 14:00', 6);

	perform apertura_funcion(9,'2025-06-27 15:00',3);
	insert into datos_de_prueba (id_orden, operacion, id_sala, f_inicio_funcion, id_pelicula) values(3,'nueva funcion', 9, '2025-06-27 15:00', 3);

	perform reserva_de_butaca(1,15,13,14);
	insert into datos_de_prueba (id_orden, operacion, id_funcion, nro_fila, nro_butaca, id_cliente) values(4, 'reserva butaca', 1,13,14,15); 

	perform reserva_de_butaca(1,15,10,5);
	insert into datos_de_prueba (id_orden, operacion, id_funcion, nro_fila, nro_butaca, id_cliente) values(5, 'reserva butaca', 1,10,5,15); 

	perform reserva_de_butaca(2,20,18,5);
	insert into datos_de_prueba (id_orden, operacion, id_funcion, nro_fila, nro_butaca, id_cliente) values(11, 'reserva butaca', 2,18,5,20); 

	--FALTAN LAS OPERACIONES DE COMPRA DE LA 6 A 10 Y LA OPCIONAL 12

	--Debería insertar datos en la tabla "datos_de_prueba"
	
end;


$$ language plpgsql;

