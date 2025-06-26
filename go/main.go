package main

import (
	"fmt"

	// Para sql
	"database/sql"
	_ "github.com/lib/pq"
	"log"

	// Para leer archivos
	"os"
)

func leerArchivo(rutaArchivo string) string {
	// Leo el archivo
	data, err := os.ReadFile(rutaArchivo)
	if err != nil {
		log.Fatal(err)
	}
	return string(data)
}

func conectarABase(prueba string) *sql.DB {
	db, err := sql.Open("postgres", "user=postgres host=localhost dbname="+ prueba +" sslmode=disable")
	if err != nil {
		log.Fatal(err)
	}
	return db
}

func main() {
	var db *sql.DB
	var err error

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

			// Conectar a postgres
			db, err := sql.Open("postgres", "user=postgres host=localhost dbname=postgres sslmode=disable")
			if err != nil {
				log.Fatal(err)
			}

			// Borrar base si existe
			_, err = db.Exec("drop database if exists chauvet_diazortiz_invernizzi_orlandau_db1")
			if err != nil {
				log.Fatal(err)
			}

			// Crear base de datos
			_, err = db.Exec(leerArchivo("../sql/crear_bd.sql"))
			if err != nil {
				log.Fatal(err)
			}

			// Cierro conexion a postgres
			db.Close()
			
			// Conecto a la nueva base creada
			db, err = sql.Open("postgres", "user=postgres host=localhost dbname=chauvet_diazortiz_invernizzi_orlandau_db1 sslmode=disable")
			fmt.Println(" Base de datos creada y conexion establecida.")

		case "2":
			fmt.Println(" Creando tablas...")
			db = conectarABase("chauvet_diazortiz_invernizzi_orlandau_db1")
			_, err = db.Exec(leerArchivo("../sql/crear_tablas.sql"))
			if err != nil {
				log.Fatal(err)
			}

		case "3":
			fmt.Println(" Agregando Pks y Fks...")
			db = conectarABase("chauvet_diazortiz_invernizzi_orlandau_db1")
			_, err = db.Exec(leerArchivo("../sql/agregar_pks_fks.sql"))
			if err != nil {
				log.Fatal(err)
			}

		case "4":
			fmt.Println(" Eliminando Pks y Fks...")
			db = conectarABase("chauvet_diazortiz_invernizzi_orlandau_db1")
			_, err = db.Exec(leerArchivo("../sql/borrar_pks_fks.sql"))
			if err != nil {
				log.Fatal(err)
			}

		case "5":
			fmt.Println(" Cargando datos desde JSON...")
			db = conectarABase("chauvet_diazortiz_invernizzi_orlandau_db1")
			_, err = db.Exec(leerArchivo("../sql/insertar_datos.sql"))
			if err != nil {
				log.Fatal(err)
			}

		case "6":
			fmt.Println(" Creando stored procedures y triggers...")
			db = conectarABase("chauvet_diazortiz_invernizzi_orlandau_db1")

			// Cargar stored procedures y triggers
			scripts := []string{
				"apertura_de_funcion.sql",
				"reserva_de_butaca.sql",
				"compra_de_butaca.sql",
				"generar_emails.sql",
				"probar_sistema.sql",
			}

			for _, script := range scripts {
				path := "../sql/sp_triggers/" + script
				_, err = db.Exec(leerArchivo(path))
				if err != nil {
					log.Fatalf("Error al ejecutar %s: %v", script, err)
				}
			}

		case "7":
			fmt.Println(" Iniciando pruebas...")
			db = conectarABase("chauvet_diazortiz_invernizzi_orlandau_db1")
			_, err = db.Exec("select probar_sistema()")
			if err != nil {
				log.Fatal(err)
			}

		case "8":
			fmt.Println(" Cargando datos en BoltDB...")
			guardarJSONEnBolt("../json/clientes.json", "clientes", "bolt.db")
			guardarJSONEnBolt("../json/salas_de_cine.json", "salas", "bolt.db")
			guardarJSONEnBolt("../json/peliculas.json", "peliculas", "bolt.db")

			fmt.Println(" Verificando contenido del bucket 'cliente'... ")
			listarBucket("bolt.db", "clientes")

		case "0":
			fmt.Println(" Saliendo...")
			return
		}
	}
}
