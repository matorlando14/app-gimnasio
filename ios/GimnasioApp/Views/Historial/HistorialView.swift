import SwiftUI
import SwiftData

struct HistorialView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \Entrenamiento.fechaInicio, order: .reverse)
    private var entrenamientos: [Entrenamiento]
    
    @State private var divisionFiltro: DivisionMuscular? = nil
    @State private var sesionParaAbrir: Entrenamiento? = nil
    
    private var completados: [Entrenamiento] {
        entrenamientos.filter { ent in
            let esCompletado = ent.completado
            let coincideDivision = divisionFiltro == nil || ent.division == divisionFiltro
            return esCompletado && coincideDivision
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Filtro horizontal por división
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Button(action: { divisionFiltro = nil }) {
                            Text("Todas")
                                .font(.subheadline)
                                .fontWeight(divisionFiltro == nil ? .bold : .regular)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 7)
                                .background(divisionFiltro == nil ? Color.blue : Color(UIColor.secondarySystemGroupedBackground))
                                .foregroundColor(divisionFiltro == nil ? .white : .primary)
                                .clipShape(Capsule())
                        }
                        
                        ForEach(DivisionMuscular.allCases) { division in
                            Button(action: { divisionFiltro = division }) {
                                HStack(spacing: 4) {
                                    Image(systemName: division.icono)
                                        .font(.caption)
                                    Text(division.rawValue)
                                        .font(.subheadline)
                                }
                                .fontWeight(divisionFiltro == division ? .bold : .regular)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 7)
                                .background(divisionFiltro == division ? Color.blue : Color(UIColor.secondarySystemGroupedBackground))
                                .foregroundColor(divisionFiltro == division ? .white : .primary)
                                .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                .background(Color(UIColor.systemGroupedBackground))
                
                // Lista de Historial
                if completados.isEmpty {
                    ContentUnavailableView(
                        "Sin entrenamientos",
                        systemImage: "calendar.badge.clock",
                        description: Text("Tus sesiones completadas aparecerán listadas aquí.")
                    )
                } else {
                    List {
                        ForEach(completados) { ent in
                            NavigationLink(destination: DetalleEntrenamientoView(entrenamiento: ent, onRepetirSesion: { nueva in
                                sesionParaAbrir = nueva
                            })) {
                                HStack(spacing: 14) {
                                    Image(systemName: ent.division.icono)
                                        .font(.title3)
                                        .foregroundColor(.blue)
                                        .frame(width: 44, height: 44)
                                        .background(Color.blue.opacity(0.1))
                                        .clipShape(Circle())
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(ent.division.rawValue)
                                            .font(.headline)
                                        
                                        HStack(spacing: 6) {
                                            Text(Formatters.formatoFechaRelativa(ent.fechaInicio))
                                            Text("•")
                                            Text(Formatters.formatoDuracion(minutos: ent.duracionMinutos))
                                        }
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    VStack(alignment: .trailing, spacing: 4) {
                                        Text(Formatters.formatoVolumen(ent.volumenTotal))
                                            .font(.subheadline.bold())
                                            .foregroundColor(.primary)
                                        Text("\(ent.seriesCompletadasCount) series")
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .onDelete(perform: eliminarEntrenamiento)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Historial")
            .fullScreenCover(item: $sesionParaAbrir) { ent in
                NavigationStack {
                    EntrenamientoActivoView(entrenamiento: ent)
                }
            }
        }
    }
    
    private func eliminarEntrenamiento(at offsets: IndexSet) {
        for index in offsets {
            let item = completados[index]
            modelContext.delete(item)
        }
        try? modelContext.save()
    }
}
