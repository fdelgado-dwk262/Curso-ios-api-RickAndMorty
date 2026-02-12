//
//  modelo.swift
//  Curso-ios-api-RickAndMorty
//
//  Created by Equipo 9 on 11/2/26.
//

import Foundation

struct Personaje: Codable, Identifiable, Hashable {
    // estructura de la API
    let id: Int
    let name: String
    let status: String
    let species: String
    let image: String
}

struct LocationData: Codable {
    let name: String
    let url: String
}

struct PersonajeDetalle : Codable, Identifiable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let image: String
    
    // si fueran opcionales deben de tener un ?
    let type: String
    let gender: String
    let origin: LocationData
    let location: LocationData
    let episode: [String] // nos retorna una Array de Url's ["/ep1", ....]
}

struct Episodio: Codable, Identifiable {
    let id: Int
    let name: String
    let episode: String
    let air_date: String // fecha de emisión
    let characters: [String] // listado de url de personajes las que hay que parsear para sacar el id del personaje y navegar
}

// la api nos retirna los personajes en un array de personajes, dado que la APIC contiene el objeto result
struct RespuestasAPI: Codable {
    // result .- por que está así en la API
    let results: [Personaje]
}
