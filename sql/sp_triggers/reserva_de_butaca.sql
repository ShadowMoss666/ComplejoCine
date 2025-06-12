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
	id_funcion int, 
	id_cliente date, 
	numero_fila time, 
	numero_butaca int

) returns boolean as $$
begin
    raise notice 'prueba :D';
end;

$$ language plpgsql;
