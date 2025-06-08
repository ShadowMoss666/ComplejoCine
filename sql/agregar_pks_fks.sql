ALTER TABLE cliente ADD constraint cliente_pk primary key (id_cliente);

ALTER TABLE sala_cine ADD constraint sala_cine_pk primary key (id_sala);

ALTER TABLE pelicula ADD constraint pelicula_pk primary key (id_pelicula);

ALTER TABLE funcion ADD constraint funcion_pk primary key (id_funcion);

ALTER TABLE butaca_por_funcion ADD constraint butaca_por_funcion_pk primary key (id_funcion,nro_fila,nro_butaca);

ALTER TABLE butaca_por_funcion ADD constraint butaca_por_funcion_fk foreign key (id_funcion) references funcion (id_funcion);



