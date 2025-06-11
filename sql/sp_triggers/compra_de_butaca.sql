create or replace function compra_de_butaca(
	id_funcion int, 
	id_cliente date, 
	numero_fila time, 
	numero_butaca int
) returns boolean as $$
	
--declare
--	resultado record;

begin 
	
	--retornar true si se logra marcar la butaca como comprada
	if
		return true;
	else
		return false;
	end if;
	
end;


$$ language plpgsql;


--esto es algo muy basico para darme una idea de como hacer stored procedures
