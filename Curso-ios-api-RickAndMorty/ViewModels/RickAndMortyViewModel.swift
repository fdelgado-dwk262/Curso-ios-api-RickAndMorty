//
//  VistaRickAndModelViewModel.swift
//  Curso-ios-api-RickAndMorty
//
//  Created by Equipo 9 on 13/2/26.
//

import SwiftUI
import Observation

// código que viene de las vistas anteriroes y limpiamos código
@Observable
class RickAndMortyViewModel {

     var personajes: [Personaje] = []
     var isLoading: Bool = false
     var errorMensage: String? = nil

    private let apiService: ApiService
    
    // por desarrollo e inestabilidad
    // se unifica y nos sirve para poder llamar a un MOCK
    // se inicializa ApiService con un valor por defecto
    // para poder testear o usarlo mientras se desarrolloa
    // Por defecto se pasa la instacia de apiService
    init(apiService: ApiService = ApiService.instancia) {
        self.apiService = apiService
    }
    
    // carga de deatos async
    func cargarDatos() async {
        isLoading = true
        errorMensage = nil

        do {
            personajes = try await apiService.obtenerPersonajes()
            print("Personajes cargados: \(personajes.count)")
        } catch {
            errorMensage =
                "No se cargaron los datos de los personajes. Inténtalo nuevamente más tarde."
        }
        isLoading = false

    }
    
}
