//
//  vistaDetallePersonaje.swift
//  Curso-ios-api-RickAndMorty
//
//  Created by Equipo 9 on 11/2/26.
//

import SwiftUI

struct vistaDetallePersonaje: View {

    @Binding var path: NavigationPath

    // tenemos que hacert un truquito
    @State private var viewModel : DetallePersonajeViewModel
    // es montar un init
    // ya que no se pueden inicializar y como hay quie pasar un personaje haque que hacerlos dentro del init
    init(personaje: Personaje, path: Binding<NavigationPath>) {
        // aqui no nos ha llegado el personaje
        // para acceder al path hay que jacer lo siguiente
        self._path = path // por debajo swift crea unas propiedades qeu se haceden de esta froma
        self._viewModel = State(initialValue: DetallePersonajeViewModel(personaje: personaje)) // aqui ya tenemos el personaje
    }
    
    
    
//    let personaje: Personaje
//    
//    // el control del estado y llamadas a la api se pasan al viewModels a igual que otras funciones asociadas
//    @State private var detalle: PersonajeDetalle?
//    @State private var episodios: [Episodio] = []
//    @State private var personajesRealcionados: [Personaje] = []
//
//    @State private var isLoading = true
//    // --------
//    
//    
//    // private let apiService = ApiService() <--- llamamso al constructor
//    private let apiService = ApiService.instancia // llamamos a la instancia
//    // --------

    var body: some View {

        ScrollView {

            // nombre e imagen del personaje

            VStack(alignment: .leading, spacing: 20) {
                AsyncImage(url: URL(string: viewModel.personaje.image)) {
                    image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 300)
                .overlay(alignment: .bottom) {

                    Text(viewModel.personaje.name)
                        .font(.largeTitle.bold())
                        .foregroundColor(.black)
                        .shadow(radius: 5)

                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    .white.opacity(0.0), .white,
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        ).opacity(0.7)
                        .frame(height: 80)
                }
                .cornerRadius(20)

                if viewModel.isLoading {
                    ProgressView("Descargando Datos...")
                        .frame(maxWidth: .infinity)
                } else if let detalle = viewModel.detalle {
                    VStack(alignment: .leading, spacing: 10) {

                        Text("Expediente #\(detalle.id)")
                            .font(.headline)
                            .foregroundStyle(.secondary)

                        Divider()

                        GridInfo(
                            titulo: "Especie",
                            valor: detalle.species,
                            icono: "cat.circle"
                        )
                        GridInfo(
                            titulo: "Genero",
                            valor: detalle.gender,
                            icono: "person.fill.questionmark"
                        )
                        GridInfo(
                            titulo: "Origen",
                            valor: detalle.origin.name,
                            icono: "globe"
                        )
                        GridInfo(
                            titulo: "Ubicación",
                            valor: detalle.location.name,
                            icono: "mappin.and.ellipse"
                        )
                    }
                    .padding()
                    .background(.gray.opacity(0.1))
                    .cornerRadius(20)
                    .padding(.horizontal)

                    // lista de Personajes asociados
                    if !viewModel.personajesRealcionados.isEmpty {
                        VStack(alignment: .leading) {
                            Text(
                                "Personajes rtelacioandos: \(viewModel.personajesRealcionados.count)"
                            )
                            .font(.title2.bold())
                            .padding(.horizontal)
                            .padding(.top)

                            ScrollView(.horizontal, showsIndicators: false) {

                                HStack(spacing: 16) {
                                    ForEach(viewModel.personajesRealcionados) {
                                        personaje in

                                        NavigationLink(value: personaje) {
                                            //NavigationLink(destination: vistaDetallePersonaje(personaje: personaje)) {

                                            VStack(alignment: .leading) {
                                                AsyncImage(
                                                    url: URL(
                                                        string: personaje.image
                                                    )
                                                ) { img in
                                                    img.resizable()
                                                        .scaledToFill()

                                                } placeholder: {
                                                    Color.gray.opacity(0.2)
                                                }
                                                .frame(width: 80, height: 80)
                                                .clipShape(.circle)
                                                .shadow(radius: 5)

                                                Text(personaje.name)
                                                    .font(.caption)
                                                    .lineLimit(2)
                                                    .multilineTextAlignment(
                                                        .center
                                                    )
                                                    .frame(width: 80)
                                                    .foregroundStyle(.primary)
                                            }
                                        }

                                    }
                                }
                                .padding(.horizontal)
                                .padding(.bottom)
                            }
                        }
                    }

                    // listado de episodios
                    VStack(alignment: .leading) {
                        Text(
                            "Aparece en los siguientes \(viewModel.episodios.count) episodios"
                        )
                        .font(.title2.bold())
                        .padding(.horizontal)

                        // no se puede usar un scrollView ya que tenemos un en uso y da probelmas

                        ForEach(viewModel.episodios) { episodio in
                            VStack(alignment: .leading) {
                                Text(
                                    "Temporada y episodio: \(episodio.episode)"
                                )  //S01E01
                                .font(.caption)
                                .padding(5)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(10)
                                HStack {
                                    Text(episodio.name)
                                        .font(Font.body.bold())

                                    Spacer()
                                    Text(episodio.air_date)
                                }

                            }
                            .padding()
                            .background(.gray.opacity(0.1))
                            .cornerRadius(20)
                            .padding(.horizontal)

                        }
                    }

                }

            }

            // detalles cargado del personaje

        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    // reseteamos el path para volver a la vista principal
                    path = NavigationPath()
                } label: {
                    Image(systemName: "house.fill")
                }
            }
        }

        .task {
            await viewModel.cargarDatosCompletos()
        }

    }
//
//    func cargarDatosCompletos() async {
//        do {
//
//            let datosDetalle = try await apiService.obterDetallePersonaje(
//                id: personaje.id
//            )
//            self.detalle = datosDetalle
//            isLoading = false
//
//            if !datosDetalle.episode.isEmpty {
//                self.episodios = try await apiService.obtenerEpisodios(
//                    urls: datosDetalle.episode
//                )
//                print("Episofios cargados: \(episodios.count)")
//            }
//
//            // para saber los personajes realcionados y sin duplicarlos
//            if !episodios.isEmpty {
//                try await cargarPersonajesRelacionados()
//            }
//
//        } catch {
//            print("Error cargando detalles del personaje: \(error)")
//        }
//    }
//
//    func cargarPersonajesRelacionados() async throws {
//
//        // al ser un set los datos duplicados los omite
//        // teniendo solo datos únicos
//        var urlsPersonajes: Set<String> = Set()
//        for episodio in episodios {
//            for personajeUrl in episodio.characters {
//                urlsPersonajes.insert(personajeUrl)
//            }
//        }
//
//        // nota .- se puede hacer en una sola línea
//        // como curiosidad .- fltMap hace lo siguiente
//        // es programación funcional
//        //
//        // let urlsPersonajes = Set(episodios.flatMap {$0.characters})
//        // pasamos de un array de arrays a un solo array
//        // flatMap .-
//        // [ ["1", "2" ], ["2", "3"], ["3", "4"]] --> [ "1", "2" , "2", "3", "3", "4"]
//        // $0. .-
//        // elimina duplicados
//        // [ "1", "2" ,"3", "4"]
//
//        // convertimso la URL de personajes a solo el numero del personaje
//        let ids: [Int] = urlsPersonajes.compactMap { urlString in
//            guard let idString = urlString.split(separator: "/").last
//            else {
//                return nil
//            }
//            return Int(idString)
//        }.filter { id in
//            // quitamos al personaje actual (seft.personaje) de la lista
//            return id != personaje.id
//        }
//
//        // limintamos el numero a mostrar de personajes a 10
//        // Ademas usamos shuffled() para que nos retoirna una lista aleatoria
//        // y de la lista aleatorios nos de los 10 primeros
//        let idsLimitados = Array(ids.shuffled().prefix(10))
//
//        self.personajesRealcionados =
//            try await apiService.obtenerPersonajesPorIds(ids: idsLimitados)
//
//        print(
//            "Cargados \(self.personajesRealcionados.count) personajes relacionados"
//        )
//    }

}

// Mini vista para crear un listado
struct GridInfo: View {
    let titulo: String
    let valor: String
    let icono: String

    var body: some View {
        HStack {
            Label(titulo, systemImage: icono)
                .foregroundStyle(.blue)
                .frame(width: 120, alignment: .leading)

            Text(valor)
                .bold()
        }
    }
}

#Preview {
    //    let personaje = Personaje(
    //        id: 1,
    //        name: "Rick Sanchez",
    //        status: "Alive",
    //        species: "Human",
    //        image: "https://rickandmortyapi.com/api/character/avatar/1.jpeg"
    //    )

    //    vistaDetallePersonaje(personaje: personaje)
    // sustituido por .-

    struct ContenedorPRevisualizacion: View {

        @State private var path = NavigationPath()
        
        let personaje = Personaje(
            id: 1,
            name: "Rick Sanchez",
            status: "Alive",
            species: "Human",
            image: "https://rickandmortyapi.com/api/character/avatar/1.jpeg"
        )

        
        var body: some View {
            NavigationStack(path: $path) {
                vistaDetallePersonaje(personaje: personaje, path: $path)
                    .navigationDestination(for: Personaje.self) { personaje in
                        vistaDetallePersonaje(personaje: personaje, path: $path)
                    }
            }
        }

    }
    return ContenedorPRevisualizacion()
}
