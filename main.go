package main

import(
	"bufio"
	"fmt"
	"os"
	"strings"
)

func main(){
	reader := bufio.NewReader(os.Stdin)

	for{
		fmt.println("\n## Menu ##")
		fmt.println("1 Crear base de datos")
		fmt.println("2 Crear tablas")
		fmt.println("3 Agregar Pks y Fks")
		fmt.println("4 Eliminar Pks y Fks")
		fmt.println("5 Cargar datos desde JSON")
		fmt.println("6 Crer stored procedures y trigger")
		fmt.println("7 Iniciar pruebas con datos_de_prueba.json")
		fmt.println("8 Cargar datos en BoltDB")
		fmt.println("0 Salir")
		fmt.Print("Opcion> ")

		// Se lee la tecla precionada y se agrega en "opcion" 
		input, _ := reader.ReadString('\n')
		opcion := string.TrimSpace(input)

		switch opcion {
			case "1":
				fmt.Println("Creando base de datos...")
				// ej: db.crearbasededatos()
			case "2":
				fmt.Println("Creando tablas...")
				// ej: db.ejecutarsql(sql/crear_tablas.sql)
			case "3":
				fmt.Println("Agregando Pks y Fks...")
				// ej: db.ejecutarsql(sql/agregar_pks_fks.sql)
			case "4":
				fmt.Println("Eliminando Pks y Fks...")
				// ej: db.ejecutarsql(sql/borrar_pks_fks.sql)
			case "5":
				fmt.Println("Cargando datos desde JSON...")
				// ej: db.cargardatosdesdejson()
			case "6":
				fmt.Println("Creando stored procedures y triggers...")
				// ej: db.ejecutarsql(sql/stored_procedures.sql)
			case "7":
				fmt.Println("Iniciando pruebas...")
				// ej: db.iniciarpruebas()
			case "8":
				fmt.Println("Cargando datos en BoltDB...")
				// ej: db.cargarboltdb()
			case "0":
				fmt.Println("Saliendo...")
				return
	}
}
