--select apertura_funcion(2,'2025-06-27 15:00',3)
--select apertura_funcion(1,'2025-06-27 14:00',6)
--select apertura_funcion(9,'2025-06-27 15:00',3)
--select reserva_de_butaca(1,15,13,14)
--select reserva_de_butaca(1,15,10,5)
--select reserva_de_butaca(2,20,18,5)
--FALTAN LAS OPERACIONES DE COMPRA DE LA 6 A 10 Y LA OPCIONAL 12

create or replace function probar_sistema(
	
) returns void as $$
	
declare

begin 
	--Debería insertar datos en la tabla "datos_de_prueba"
	
end;


$$ language plpgsql;

