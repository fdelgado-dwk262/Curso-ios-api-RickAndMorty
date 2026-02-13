//
//  DetallePersonajeViewModel.swift
//  Curso-ios-api-RickAndMorty
//
//  Created by Equipo 9 on 13/2/26.
//

import SwiftUI
import Observation

// código que viene de las vistas anteriroes y limpiamos código
@Observable
class DetallePersonajeViewModel {

    let personaje: Personaje

    var detalle: PersonajeDetalle?
    var episodios: [Episodio] = []
    var personajesRealcionados: [Personaje] = []

    var isLoading = true

    private let apiService: ApiService
    
    // es el constructor
    init(personaje: Personaje, apiService: ApiService = ApiService.instancia) {
        self.personaje = personaje
        self.apiService = apiService
    }

    
    func cargarDatosCompletos() async {
        do {

            let datosDetalle = try await apiService.obterDetallePersonaje(
                id: personaje.id
            )
            self.detalle = datosDetalle
            isLoading = false

            if !datosDetalle.episode.isEmpty {
                self.episodios = try await apiService.obtenerEpisodios(
                    urls: datosDetalle.episode
                )
                print("Episofios cargados: \(episodios.count)")
            }

            // para saber los personajes realcionados y sin duplicarlos
            if !episodios.isEmpty {
                try await cargarPersonajesRelacionados()
            }

        } catch {
            print("Error cargando detalles del personaje: \(error)")
        }
    }

    func cargarPersonajesRelacionados() async throws {

        // al ser un set los datos duplicados los omite
        // teniendo solo datos únicos
        var urlsPersonajes: Set<String> = Set()
        for episodio in episodios {
            for personajeUrl in episodio.characters {
                urlsPersonajes.insert(personajeUrl)
            }
        }

        // nota .- se puede hacer en una sola línea
        // como curiosidad .- fltMap hace lo siguiente
        // es programación funcional
        //
        // let urlsPersonajes = Set(episodios.flatMap {$0.characters})
        // pasamos de un array de arrays a un solo array
        // flatMap .-
        // [ ["1", "2" ], ["2", "3"], ["3", "4"]] --> [ "1", "2" , "2", "3", "3", "4"]
        // $0. .-
        // elimina duplicados
        // [ "1", "2" ,"3", "4"]

        // convertimso la URL de personajes a solo el numero del personaje
        let ids: [Int] = urlsPersonajes.compactMap { urlString in
            guard let idString = urlString.split(separator: "/").last
            else {
                return nil
            }
            return Int(idString)
        }.filter { id in
            // quitamos al personaje actual (seft.personaje) de la lista
            return id != personaje.id
        }

        // limintamos el numero a mostrar de personajes a 10
        // Ademas usamos shuffled() para que nos retoirna una lista aleatoria
        // y de la lista aleatorios nos de los 10 primeros
        let idsLimitados = Array(ids.shuffled().prefix(10))

        self.personajesRealcionados =
            try await apiService.obtenerPersonajesPorIds(ids: idsLimitados)

        print(
            "Cargados \(self.personajesRealcionados.count) personajes relacionados"
        )
    }

}
