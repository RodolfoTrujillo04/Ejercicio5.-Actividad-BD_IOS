import Foundation
import SQLite3

class DatabaseManager {
    
    var db: OpaquePointer?
    
    func getDatabasePath() -> String {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        let documentDirectory = paths[0]
        return documentDirectory.appendingPathComponent("miBD.sqlite").path
    }
    
    func openDatabase() {
        if sqlite3_open(getDatabasePath(), &db) == SQLITE_OK {
            print("Conectado correctamente")
        } else {
            print("Error al conectar")
        }
    }
    
    func createTable() {
        let query = """
        CREATE TABLE IF NOT EXISTS usuarios(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT
        );
        """
        var statement: OpaquePointer?
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            if sqlite3_step(statement) == SQLITE_DONE {
                print("Tabla creada")
            }
        }
        sqlite3_finalize(statement)
    }
    
    func insert(nombre: String) {
        let query = "INSERT INTO usuarios (nombre) VALUES (?);"
        var statement: OpaquePointer?
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_text(statement, 1, (nombre as NSString).utf8String, -1, nil)
            if sqlite3_step(statement) == SQLITE_DONE {
                print("Dato insertado")
            }
        }
        sqlite3_finalize(statement)
    }
    
    // ✅ NUEVO: Retorna tuplas (id, nombre)
    func fetch() -> [(id: Int, nombre: String)] {
        let query = "SELECT id, nombre FROM usuarios;"
        var statement: OpaquePointer?
        var usuarios: [(id: Int, nombre: String)] = []
        
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            while sqlite3_step(statement) == SQLITE_ROW {
                let id = Int(sqlite3_column_int(statement, 0))
                let nombre = String(cString: sqlite3_column_text(statement, 1))
                usuarios.append((id: id, nombre: nombre))
            }
        }
        sqlite3_finalize(statement)
        return usuarios
    }
    
    // ✅ NUEVO: Actualizar nombre por ID
    func update(id: Int, nuevoNombre: String) {
        let query = "UPDATE usuarios SET nombre = ? WHERE id = ?;"
        var statement: OpaquePointer?
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_text(statement, 1, (nuevoNombre as NSString).utf8String, -1, nil)
            sqlite3_bind_int(statement, 2, Int32(id))
            if sqlite3_step(statement) == SQLITE_DONE {
                print("Dato actualizado")
            }
        }
        sqlite3_finalize(statement)
    }
    
    // ✅ NUEVO: Eliminar por ID
    func delete(id: Int) {
        let query = "DELETE FROM usuarios WHERE id = ?;"
        var statement: OpaquePointer?
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_int(statement, 1, Int32(id))
            if sqlite3_step(statement) == SQLITE_DONE {
                print("Dato eliminado")
            }
        }
        sqlite3_finalize(statement)
    }
}
