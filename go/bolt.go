package main

import (
	"encoding/json" //  Para convertir structs o maps en JSON
	"log" // Manejo de errores mas prolijos
	"fmt"
	"os"

	bolt "go.etcd.io/bbolt" // Paquete de BoltDB para trabajar con bases de datos NoSQL
)
// GuardarEnBolt guarda un objeto (como cliente, sala, etc.) en BoltDB
// - nombreDB, nombre del archivo .db
// - bucket: tipo de dato ("clientes", "peliculas", etc)
// - datos: objeto a guardar (como map o struct)
// - id: clave unica con la que se guardara el objeto
func guardarEnBolt(nombreDB string, bucket string, datos interface{}, id string) {
	db, err := bolt.Open(nombreDB, 0600, nil) // Abre o crea si no existe, el archivo .db, 0600 son los permisos: solo lectura y escritura para el usuario
	if err != nil {
		log.Fatal(err)
	}
	defer db.Close() // Convencion, buena practica (cierre de la base de datos)

	// Inicia transaccion de escritura. BoltDB permite una escritura a la vez, por eso se usa Update()
	err = db.Update(func(tx *bolt.Tx) error {
		b, err := tx.CreateBucketIfNotExists([]byte(bucket)) // Crea un "bucket" si no existe. (conjunto de pares clave-valor como una tabla)
		// Error si falla crear o abrir bucket
		if err != nil { 
			return err
		}

		// Convierte "datos" a JSON([]bytes). BoltDB solo guarda bytes, asi que se convierte antes
		jsonBytes, err := json.Marshal(datos)
		// Error al convertir el objeto
		if err != nil {
			return err
		}

		// Guarda datos en el bucket, usando id como clave, json como valor
		return b.Put([]byte(id), jsonBytes)
	})

	if err != nil {
		log.Fatal(err)
	}
}

// Guardar objetos leidos desde un archivo JSON en un bucket de BoltdDB
// - ruta: ruta al archivo JSON(ej: "../json/clientes.json")
// - bucket: nombre del bucket donde se guarda(ej: "clientes")
// - nombreDB: nombre del archivo de la base BoltDB(ej: "bolt.db")
func guardarJSONEnBolt(ruta string, bucket string, nombreDB string) {
	file, err := os.ReadFile(ruta)
	if err != nil {
		log.Fatal(err)
	}

	// Declara lista tipo slice de objetos JSON genericos, representada como mapas clave-valor
	// ej: json = [{"id_cliente":1,"nombre":"ken"}, {...}]
	// entonces = lista[0]["nombre"] == "ken
	var lista []map[string]interface{}
	err = json.Unmarshal(file, &lista) // Convierte el contenido del archivo json en la estructura lista para poder trabajarla como datos en memoria
	if err != nil {
		log.Fatal(err)
	}

	// Se recorre cada objeto (cada item es un map que representa una fila de datos)
	for _, item := range lista {
		id := fmt.Sprintf("%v", item["id_"+bucket[:len(bucket)-1]]) // Genera el valor de la clave para guardar en BoltDB (bucket="cliente", entonces "id_"+"cliente" = "id_cliente"
		guardarEnBolt(nombreDB, bucket, item, id)
	}
}

// Funcion para visualizar las listas del punto 8
func listarBucket(nombreDB string, bucket string) {
	db, err := bolt.Open(nombreDB, 0600, nil)
	if err != nil {
		log.Fatal(err)
	}
	defer db.Close()

	err = db.View(func(tx *bolt.Tx) error {
		b := tx.Bucket([]byte(bucket))
		if b == nil {
			fmt.Printf("Bucket '%s' no encontrado.\n", bucket)
			return nil
		}

		fmt.Printf("\n### Contenido del bucket '%s' ###\n", bucket)
		return b.ForEach(func(k, v [] byte) error {
			fmt.Printf("ID: %s\n", k)
			fmt.Printf("Datos: %s\n", v)
			fmt.Println("-------------------")
			return nil
		})
	})
	if err != nil {
		log.Fatal(err)
	}
}
