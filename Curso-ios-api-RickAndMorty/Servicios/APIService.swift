//
//  APIService.swift
//  Curso-ios-api-RickAndMorty
//
//  Created by Equipo 9 on 11/2/26.
//

import Foundation

// para la gestiónd de los posibles errores que se puedan dar
enum NetworkError: Error {
    case urlInvalida
    case errorServidor(statusCode: Int)
    case errorDatos(detalle: String, errorOriginal: Error?)

    // descipción
    var description: String {
        switch self {
        case .urlInvalida:
            return " La Url es invalida"
        case .errorServidor(let statusCode):
            return "Error con el servidor, status code: \(statusCode)"
        case .errorDatos(let detalle, let errorOriginal):
            if let error = errorOriginal {
                return
                    "\(detalle). Error original: \(error.localizedDescription)"
            }
            return detalle
        }
    }
}

// lo ampliaremos a futuro

// Clase API services
class ApiService {

    // 13 mfeb 2026
    // convertimo la clase en singleton
    // y modificamos el resto del código para hacer la llamada a la instancia
    // una única instancia y los accesos son compartidos
    static let instancia = ApiService()
    
    // ponemos como privado como privada
    private init() {}
    
    // --------------
    
    // creamos una función para obtener personajes
    func obtenerPersonajes() async throws -> [Personaje] {

        guard let url = URL(string: "https://rickandmortyapi.com/api/character")
        else {
            throw NetworkError.urlInvalida
        }

        // descarga los datos
        let (data, response) = try await URLSession.shared.data(from: url)

        // Comnprobamos servidor activo
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.errorServidor(statusCode: 0)
        }

        // Comnprobamos si el estado es OK (200
        guard let httpResponse = response as? HTTPURLResponse,
            httpResponse.statusCode == 200
        else {
            throw NetworkError.errorServidor(
                statusCode: httpResponse.statusCode
            )
        }

        // Decodificador
        // do para ver si esta todo y el catch erro personalizado
        do {
            let respuesta = try JSONDecoder().decode(
                RespuestasAPI.self,
                from: data
            )
            return respuesta.results  // array de personajes
        } catch {
            // siempre hay que comprobar los errores
            print("Error de decodificación \(error)")
            throw NetworkError.errorDatos(
                detalle: "no se ha podido interpretar los datos del servidor",
                errorOriginal: error
            )
        }

    }

    // para obtener el detalle del personaje
    // pasamos el ide

    func obterDetallePersonaje(id: Int) async throws -> PersonajeDetalle {
        guard
            let url = URL(
                string: "https://rickandmortyapi.com/api/character/\(id)"
            )
        else {
            throw NetworkError.urlInvalida
        }
        // descarga los datos
        let (data, response) = try await URLSession.shared.data(from: url)

        // Comnprobamos servidor activo
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.errorServidor(statusCode: 0)
        }

        // Comnprobamos si el estado es OK (200
        guard let httpResponse = response as? HTTPURLResponse,
            httpResponse.statusCode == 200
        else {
            throw NetworkError.errorServidor(
                statusCode: httpResponse.statusCode
            )
        }

        // Decodificador
        // do para ver si esta todo y el catch erro personalizado
        do {
            let respuesta = try JSONDecoder().decode(
                PersonajeDetalle.self,
                from: data
            )
            return respuesta  // array de personajes
        } catch {
            // siempre hay que comprobar los errores
            print("Error de decodificación \(error)")
            throw NetworkError.errorDatos(
                detalle: "no se ha podido interpretar los datos del servidor",
                errorOriginal: error
            )
        }

    }

    func obtenerEpisodios(urls: [String]) async throws -> [Episodio] {

        // controla listado de url este vacio
        guard !urls.isEmpty else {
            return []
        }

        // ----------------------------

        // 1º estraer los id de las url
        // convertir "http:// ...... episode/10" --> "10"
        // magia negra o codigo funcionar
        // solo nos dara los que tenga datos y no los nil
        let ids = urls.compactMap { urlString -> String? in
            // nos busca el ultimo "/" y nos retorna el contenido de después
            return urlString.split(separator: "/").last?.description
        }.joined(separator: ",")  // añadinmos todos los string separados por comas en una string resultado ids = "1,2,3,5"

        // ----------------------------

        // 2ª con el dato anteriro montamos una url para obtener datos del servidor
        guard
            let url = URL(
                string: "https://rickandmortyapi.com/api/episode/\(ids)"
            )
        else {
            throw NetworkError.urlInvalida
        }
        let (data, response) = try await URLSession.shared.data(from: url)

        // Comnprobamos servidor activo
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.errorServidor(statusCode: 0)
        }

        // Comnprobamos si el estado es OK (200
        guard let httpResponse = response as? HTTPURLResponse,
            httpResponse.statusCode == 200
        else {
            throw NetworkError.errorServidor(
                statusCode: httpResponse.statusCode
            )
        }

        // ----------------------------

        // 3º Hacemos la decodificación de una froma distinta de como lo estamos ha iendo
        // Nota revisar este apartado como caso de uso diferente

        // decodificamos varios episiodios
        if let variosEpisodios = try? JSONDecoder().decode(
            [Episodio].self,
            from: data
        ) {
            return variosEpisodios
        }

        // 👁️ ojo .-
        // Hay veces que un personaje esta en un solo episofio y la API retorna un objeto no un array
        // debemos de hacer la decodificación sin array.
        else if let unEpisodio = try? JSONDecoder().decode(
            Episodio.self,
            from: data
        ) {
            return [unEpisodio]
        }

        // ----------------------------

        // 4º en caso de error del servidor

        throw NetworkError.errorDatos(
            detalle:
                "Formato no reconocido en los datos devueltos por el servidor",
            errorOriginal: nil
        )

    }
    
    func obtenerPersonajesPorIds(ids: [Int]) async throws -> [Personaje] {
     
        guard !ids.isEmpty else {
            return []
        }
        
        // convetir los id string
        let idsString = ids.map { String($0) }.joined(separator: ",")
        
        
        guard
            let url = URL(
                string: "https://rickandmortyapi.com/api/character/\(idsString)"
            )
        else {
            throw NetworkError.urlInvalida
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.errorServidor(statusCode: 0)
        }
        
        // Comnprobamos si el estado es OK (200
        guard let httpResponse = response as? HTTPURLResponse,
            httpResponse.statusCode == 200
        else {
            throw NetworkError.errorServidor(
                statusCode: httpResponse.statusCode
            )
        }

        // ----------------------------

        if let variosPersonajes = try? JSONDecoder().decode(
            [Personaje].self,
            from: data
        ) {
            return variosPersonajes
        }

        // 👁️ ojo .-
        // Hay veces que un personaje esta en un solo episofio y la API retorna un objeto no un array
        // debemos de hacer la decodificación sin array.
        else if let unPersonaje = try? JSONDecoder().decode(
            Personaje.self,
            from: data
        ) {
            return [unPersonaje]
        }

        // ----------------------------

        // 4º en caso de error del servidor

        throw NetworkError.errorDatos(
            detalle:
                "Formato no reconocido en los datos devueltos por el servidor",
            errorOriginal: nil
        )
        
    }

}
