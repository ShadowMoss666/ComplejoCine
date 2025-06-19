create or replace function probar_sistema(
	
) returns void as $$
	
declare

begin 
	perform apertura_funcion(2,'2025-06-27 15:00',3);
	perform apertura_funcion(1,'2025-06-27 14:00',6);
	perform apertura_funcion(9,'2025-06-27 15:00',3);
	perform reserva_de_butaca(1,15,13,14);
	perform reserva_de_butaca(1,15,10,5);
	perform reserva_de_butaca(2,20,18,5);
	--FALTAN LAS OPERACIONES DE COMPRA DE LA 6 A 10 Y LA OPCIONAL 12

	--Debería insertar datos en la tabla "datos_de_prueba"
	
end;


$$ language plpgsql;

