ALTER TABLE cliente ADD constraint cliente_pk primary key (id_cliente);

ALTER TABLE sala_cine ADD constraint sala_cine_pk primary key (id_sala);

ALTER TABLE pelicula ADD constraint pelicula_pk primary key (id_pelicula);

ALTER TABLE funcion ADD constraint funcion_pk primary key (id_funcion);

ALTER TABLE butaca_por_funcion ADD constraint butaca_por_funcion_pk primary key (id_funcion,nro_fila,nro_butaca);

ALTER TABLE butaca_por_funcion ADD constraint butaca_por_funcion_fk foreign key (id_funcion) references funcion (id_funcion);

-- funcion.id_sala → sala_cine.id_sala
ALTER TABLE funcion
ADD CONSTRAINT funcion_sala_fk FOREIGN KEY (id_sala) REFERENCES sala_cine(id_sala);

-- funcion.id_pelicula → pelicula.id_pelicula
ALTER TABLE funcion
ADD CONSTRAINT funcion_pelicula_fk FOREIGN KEY (id_pelicula) REFERENCES pelicula(id_pelicula);

-- butaca_por_funcion.id_cliente → cliente.id_cliente
ALTER TABLE butaca_por_funcion
ADD CONSTRAINT butaca_cliente_fk FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente);

-- error.id_sala → sala_cine.id_sala
ALTER TABLE error
ADD CONSTRAINT error_sala_fk FOREIGN KEY (id_sala) REFERENCES sala_cine(id_sala);

-- error.id_pelicula → pelicula.id_pelicula
ALTER TABLE error
ADD CONSTRAINT error_pelicula_fk FOREIGN KEY (id_pelicula) REFERENCES pelicula(id_pelicula);

-- error.id_funcion → funcion.id_funcion
ALTER TABLE error
ADD CONSTRAINT error_funcion_fk FOREIGN KEY (id_funcion) REFERENCES funcion(id_funcion);

-- error.id_cliente → cliente.id_cliente
ALTER TABLE error
ADD CONSTRAINT error_cliente_fk FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente);
