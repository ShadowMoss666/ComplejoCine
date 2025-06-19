package main

import (
	"fmt"

	//para sql
	"database/sql"
	_ "github.com/lib/pq"
	"log"

	//para leer archivos
	"os"
)

func leerArchivo(rutaArchivo string) string {
	//leo el archivo
	data, err := os.ReadFile(rutaArchivo)
	if err != nil {
		log.Fatal(err)
	}

	//casteo el archivo a string
	instruccionesEnString := string(data)
	return instruccionesEnString
}

func main() {

	//conectar BD
	db, err := sql.Open("postgres", "user=postgres host=localhost dbname=postgres sslmode=disable")
	if err != nil {
		log.Fatal(err)
	}
	defer db.Close()

	//borrar BD al ejecutar el programa
	_, err = db.Exec("drop database if exists chauvet_diazortiz_invernizzi_orlandau_db1")
	if err != nil {
		log.Fatal(err)
	}

	for {
		fmt.Println("\n## Menu ##")
		fmt.Println("1 Crear base de datos")
		fmt.Println("2 Crear tablas")
		fmt.Println("3 Agregar Pks y Fks")
		fmt.Println("4 Eliminar Pks y Fks")
		fmt.Println("5 Cargar datos desde JSON")
		fmt.Println("6 Crear stored procedures y trigger")
		fmt.Println("7 Iniciar pruebas con datos_de_prueba.json")
		fmt.Println("8 Cargar datos en BoltDB")
		fmt.Println("0 Salir")
		fmt.Print("Opcion> ")

		// Se lee la tecla presionada y se agrega en "opcion"
		opcion := ""
		fmt.Scanf("%s", &opcion)
		fmt.Printf("%s", opcion)

		switch opcion {
		case "1":
			fmt.Println(" Creando base de datos...")

			_, err = db.Exec(leerArchivo("../sql/crear_bd.sql"))
			if err != nil {
				log.Fatal(err)
			}

		case "2":
			fmt.Println(" Creando tablas...")

			_, err = db.Exec(leerArchivo("../sql/crear_tablas.sql"))
			if err != nil {
				log.Fatal(err)
			}

		case "3":
			fmt.Println(" Agregando Pks y Fks...")

			_, err = db.Exec(leerArchivo("../sql/agregar_pks_fks.sql"))
			if err != nil {
				log.Fatal(err)
			}

		case "4":
			fmt.Println(" Eliminando Pks y Fks...")

			_, err = db.Exec(leerArchivo("../sql/borrar_pks_fks.sql"))
			if err != nil {
				log.Fatal(err)
			}

		case "5":
			fmt.Println(" Cargando datos desde JSON...")

			//solo carga datos de la tabla cliente y es hardcodeado!!
			_, err = db.Exec(leerArchivo("../sql/insertar_datos.sql"))
			if err != nil {
				log.Fatal(err)
			}

			//de prueba, para ver si la tabla carga correctamente (no anda aún)
			_, err = db.Exec("select * from cliente")
			if err != nil {
				log.Fatal(err)
			}

		case "6":
			fmt.Println(" Creando stored procedures y triggers...")
			
			//Apertura de función
			_, err = db.Exec(leerArchivo("../sql/sp_triggers/apertura_de_funcion.sql"))
			if err != nil {
				log.Fatal(err)
			}
			
			
			//Reserva de butaca
			_, err = db.Exec(leerArchivo("../sql/sp_triggers/reserva_de_butaca.sql"))
			if err != nil {
				log.Fatal(err)
			}
			
			//Generar emails
			_, err = db.Exec(leerArchivo("../sql/sp_triggers/generar_emails.sql"))
			if err != nil {
				log.Fatal(err)
			}
			
		case "7":
			//No imprime aún!
			fmt.Println(" Iniciando pruebas...")
			
			_, err = db.Exec("select aperturafuncion(2,'2025-06-27 15:00',3)")
			if err != nil {
				log.Fatal(err)
			}
			
			_, err = db.Exec("select aperturafuncion(1,'2025-06-27 14:00',6)")
			if err != nil {
				log.Fatal(err)
			}
			
			_, err = db.Exec("select aperturafuncion(9,'2025-06-27 15:00',3)")
			if err != nil {
				log.Fatal(err)
			}
			
			_, err = db.Exec("select reserva_de_butaca(1,15,13,14)")
			if err != nil {
				log.Fatal(err)
			}
			
			_, err = db.Exec("select reserva_de_butaca(1,15,10,5)")
			if err != nil {
				log.Fatal(err)
			}
			
		case "8":
			fmt.Println(" Cargando datos en BoltDB...")
			// ej: db.cargarboltdb()
		case "0":
			fmt.Println(" Saliendo...")
			return
		}
	}
}
