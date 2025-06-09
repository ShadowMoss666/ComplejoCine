alter table cliente add constraint cliente_pk primary key (id_cliente);

alter table sala_cine add constraint sala_cine_pk primary key (id_sala);

alter table pelicula add constraint pelicula_pk primary key (id_pelicula);

alter table funcion add constraint funcion_pk primary key (id_funcion);

alter table error add constraint error_pk primary key (id_error);

alter table butaca_por_funcion add constraint butaca_por_funcion_pk primary key (id_funcion,nro_fila,nro_butaca);

alter table butaca_por_funcion add constraint butaca_por_funcion_fk foreign key (id_funcion) references funcion (id_funcion);

