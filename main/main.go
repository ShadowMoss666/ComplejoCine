package main

import(
	"fmt"
	
	//para sql
	"database/sql"
	_ "github.com/lib/pq"
	"log"
	
	//para leer archivos
	"os"
	
)

func conectarBD(){
	db,err := sql.Open("postgres", "user=lucifer host=localhost dbname=postgres sslmode=disable")
	if err != nil {
		log.Fatal(err)
	}
	defer db.Close()

}

func main(){

	for{
		fmt.Println("\n## Menu ##")
		fmt.Println("1 Crear base de datos")
		fmt.Println("2 Crear tablas")
		fmt.Println("3 Agregar Pks y Fks")
		fmt.Println("4 Eliminar Pks y Fks")
		fmt.Println("5 Cargar datos desde JSON")
		fmt.Println("6 Crer stored procedures y trigger")
		fmt.Println("7 Iniciar pruebas con datos_de_prueba.json")
		fmt.Println("8 Cargar datos en BoltDB")
		fmt.Println("0 Salir")
		fmt.Print("Opcion> ")

		// Se lee la tecla precionada y se agrega en "opcion" 
		opcion:= ""
		fmt.Scanf("%s",&opcion)
		fmt.Printf("%s", opcion)
		
		switch opcion {
			case "1":
				fmt.Println(" Creando base de datos...")
				//conectarBD()
				
				//hay que refactorizar en conectarBD()
				db,err := sql.Open("postgres", "user=postgres host=localhost dbname=postgres sslmode=disable")
				if err != nil {
				log.Fatal(err)
				}
				defer db.Close()
				
				//obligatorio usar DROP en exec, no es instrucciones
				_, err = db.Exec("drop database if exists chauvet_diazortiz_invernizzi_orlandau_db1")
				if err != nil {
					log.Fatal(err)
				}
				
				//leo el archivo
				//tambien se puede refactorizar
				data, err := os.ReadFile("/home/lilo/trabajo-practico-bases-de-datos-i/sql/tablas/crear_bd.sql")
				if err != nil {
					log.Fatal(err)
				}
				//casteo el archivo a string
				instrucciones := string(data)
				
				_, err = db.Exec(instrucciones)
				if err != nil {
					log.Fatal(err)
				}
			
			case "2":
				fmt.Println(" Creando tablas...")
				
				//hay que refactorizar en conectarBD()
				db,err := sql.Open("postgres", "user=postgres host=localhost dbname=postgres sslmode=disable")
				if err != nil {
				log.Fatal(err)
				}
				defer db.Close()
				
				//tambien se puede refactorizar
				data, err := os.ReadFile("/home/lilo/trabajo-practico-bases-de-datos-i/sql/tablas/crear_tablas.sql")
				if err != nil {
					log.Fatal(err)
				}
				//casteo el archivo a string
				instrucciones := string(data)
				
				_, err = db.Exec(instrucciones)
				if err != nil {
					log.Fatal(err)
				}
				
			case "3":
				fmt.Println(" Agregando Pks y Fks...")
				// ej: db.ejecutarsql(sql/agregar_pks_fks.sql)
			case "4":
				fmt.Println(" Eliminando Pks y Fks...")
				// ej: db.ejecutarsql(sql/borrar_pks_fks.sql)
			case "5":
				fmt.Println(" Cargando datos desde JSON...")
				// ej: db.cargardatosdesdejson()
			case "6":
				fmt.Println(" Creando stored procedures y triggers...")
				// ej: db.ejecutarsql(sql/stored_procedures.sql)
			case "7":
				fmt.Println(" Iniciando pruebas...")
				// ej: db.iniciarpruebas()
			case "8":
				fmt.Println(" Cargando datos en BoltDB...")
				// ej: db.cargarboltdb()
			case "0":
				fmt.Println(" Saliendo...")
				return
		}
	}
}
