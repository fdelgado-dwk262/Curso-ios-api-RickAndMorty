//
//  ContentView.swift
//  Curso-ios-api-RickAndMorty
//
//  Created by Equipo 9 on 11/2/26.
//

import SwiftUI

struct vistaRickAndMorty: View {

    // variables de estado
    @State private var personajes: [Personaje] = []
    @State private var isLoading: Bool = false
    @State private var errorMensage: String? = nil

    private let apiService = ApiService()
    
    // creanmos un navigations path()
    // lo resetea y vuelve a la vista padre
    // navegación programática 
    @State private var path = NavigationPath()

    var body: some View {

        // navegación programática (A)
        NavigationStack(path: $path) {

            VStack {
                if isLoading {
                    ProgressView("Cargando...")
                        .controlSize(.extraLarge)

                    // si errormensage no es nil, ejecuta los iguiente
                } else if let errorMensage {
                    ContentUnavailableView(
                        "Error",
                        systemImage: "exclamationmark.triangle",
                        description: Text(errorMensage)
                    )

                    Button("Reintentar") {
                        Task {
                            await cargarDatos()
                        }
                    }
                } else {
                    List(personajes) { personaje in
                        
                        // con el path de tal fomra que tendremos una navegación completa
                        // el dato debe de ser "haseable"
                        // navegación programática (B)
                        NavigationLink(value: personaje) {
                        
//                        NavigationLink(destination: vistaDetallePersonaje(personaje: personaje)) {
                            
                            HStack {
                                // carga de imagen
                                AsyncImage(url: URL(string: personaje.image)) {
                                    image in
                                    image.resizable().scaledToFit()
                                } placeholder: {
                                    Color.gray.opacity(0.2)
                                }
                                .frame(width: 60, height: 60)
                                .clipShape(Circle())
                                
                                VStack(alignment: .leading) {
                                    Text(personaje.name)
                                        .font(.headline)
                                    
                                    Text(
                                        "\(personaje.species) - \(personaje.status)"
                                    )
                                    .font(.subheadline)
                                }
                                Spacer()
                                Image(systemName: "circle.fill")
                                    .foregroundStyle(
                                        personaje.status == "Alive" ? .green : .red
                                    )
                                
                            }
                        }
                    }
                }

            }

            .navigationTitle("La API de Rick & Morty")
            // añadimos el navigatiosn destination unido con lo del haseble
            // navegación programática (C)
            .navigationDestination(for: Personaje.self, destination: { personaje in
                vistaDetallePersonaje(personaje: personaje, path: $path)
            })
            
            .task {
                await cargarDatos()
            }
        }

    }

    // carga de deatos async
    func cargarDatos() async {
        isLoading = true
        errorMensage = nil

        do {
            personajes = try await apiService.obtenerPersonajes()
        } catch {
            errorMensage =
                "No se cargaron los datos de los personajes. Inténtalo nuevamente más tarde."
        }
        isLoading = false

    }
}

#Preview {
    vistaRickAndMorty()
}
