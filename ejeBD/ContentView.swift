import SwiftUI

struct ContentView: View {
    
    let db = DatabaseManager()
    
    @State private var nombre = ""
    @State private var lista: [(id: Int, nombre: String)] = []
    
    // Estados para edición
    @State private var editando = false
    @State private var idEditando: Int? = nil
    @State private var nombreEditado = ""
    
    var body: some View {
        VStack(spacing: 20) {
            
            Text("Mi primera conexion BD!")
                .font(.title)
            
            TextField("Nombre", text: $nombre)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
            
            Button("Guardar") {
                db.insert(nombre: nombre)
                lista = db.fetch()
                nombre = ""
            }
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
            
            List(lista, id: \.id) { item in
                HStack {
                    Text(item.nombre)
                    
                    Spacer()
                    
                    //  Botón Editar
                    Button {
                        idEditando = item.id
                        nombreEditado = item.nombre
                        editando = true
                    } label: {
                        Image(systemName: "pencil")
                            .foregroundColor(.orange)
                    }
                    .buttonStyle(BorderlessButtonStyle())
                    
                    //  Botón Borrar
                    Button {
                        db.delete(id: item.id)
                        lista = db.fetch()
                    } label: {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                    }
                    .buttonStyle(BorderlessButtonStyle())
                }
            }
        }
        .onAppear {
            db.openDatabase()
            db.createTable()
            lista = db.fetch()
        }
        // Sheet para editar
        .sheet(isPresented: $editando) {
            VStack(spacing: 20) {
                Text("Editar nombre")
                    .font(.headline)
                
                TextField("Nuevo nombre", text: $nombreEditado)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                
                HStack(spacing: 20) {
                    Button("Cancelar") {
                        editando = false
                    }
                    .padding()
                    .background(Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    
                    Button("Guardar") {
                        if let id = idEditando {
                            db.update(id: id, nuevoNombre: nombreEditado)
                            lista = db.fetch()
                        }
                        editando = false
                    }
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
            }
            .padding()
        }
    }
}
