import SwiftUI
import SwiftData

struct TarjetaEjercicioView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var registro: RegistroEjercicio
    
    @Query private var todosLosRegistros: [RegistroEjercicio]
    @State private var mostrarDialogoDescanso = false
    
    // MARK: - Cálculo del Historial Rápido
    private var textoUltimaVez: String {
        guard let idEjercicioActual = registro.ejercicio?.id else { return "Sin historial" }
        
        // Filtramos todos los registros históricos de este ejercicio en sesiones completadas
        let historialDelEjercicio = todosLosRegistros
            .filter {
                $0.ejercicio?.id == idEjercicioActual &&
                $0.entrenamiento?.completado == true &&
                $0.id != registro.id
            }
            .sorted {
                ($0.entrenamiento?.fechaInicio ?? Date.distantPast) > ($1.entrenamiento?.fechaInicio ?? Date.distantPast)
            }
        
        guard let ultimoRegistro = historialDelEjercicio.first else {
            return "Primera vez haciendo este ejercicio"
        }
        
        let seriesOrdenadas = ultimoRegistro.series.filter { $0.completada }.sorted { $0.numero < $1.numero }
        if seriesOrdenadas.isEmpty {
            return "Primera vez haciendo este ejercicio"
        }
        
        let resumen = seriesOrdenadas.map { serie in
            let pesoStr = Formatters.formatoPesoLimpio(serie.peso)
            return "\(pesoStr) kg × \(serie.repeticiones)"
        }.joined(separator: ", ")
        
        return "Última vez: \(resumen)"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // MARK: - Cabecera de la Tarjeta
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(registro.ejercicio?.nombre ?? "Ejercicio")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    if let grupo = registro.ejercicio?.grupoMuscular {
                        HStack(spacing: 6) {
                            Image(systemName: grupo.icono)
                                .font(.caption2)
                            Text(grupo.rawValue)
                                .font(.caption2)
                                .fontWeight(.medium)
                            Text("•")
                                .font(.caption2)
                            Image(systemName: "timer")
                                .font(.caption2)
                            Text("\(registro.descansoSegundos)s descanso")
                                .font(.caption2)
                        }
                        .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                // Menú de opciones
                Menu {
                    Menu("Tiempo de descanso") {
                        Button("45 segundos") { registro.descansoSegundos = 45 }
                        Button("60 segundos (1 min)") { registro.descansoSegundos = 60 }
                        Button("90 segundos (1.5 min)") { registro.descansoSegundos = 90 }
                        Button("120 segundos (2 min)") { registro.descansoSegundos = 120 }
                        Button("180 segundos (3 min)") { registro.descansoSegundos = 180 }
                    }
                    
                    Divider()
                    
                    Button(role: .destructive) {
                        eliminarRegistro()
                    } label: {
                        Label("Eliminar ejercicio", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.secondary)
                        .padding(8)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 8)
            
            // MARK: - Historial Rápido de Sobrecarga Progresiva
            HStack(spacing: 6) {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(textoUltimaVez)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
            
            // MARK: - Encabezados de Columnas
            HStack(spacing: 12) {
                Text("SERIE")
                    .frame(width: 44, alignment: .leading)
                Spacer()
                Text("PESO")
                    .frame(width: 68, alignment: .center)
                Text("REPS")
                    .frame(width: 68, alignment: .center)
                Text("✓")
                    .frame(width: 44, alignment: .center)
            }
            .font(.caption.bold())
            .foregroundColor(.secondary)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color(UIColor.tertiarySystemGroupedBackground))
            
            // MARK: - Filas de Series
            VStack(spacing: 0) {
                let seriesOrdenadas = registro.series.sorted(by: { $0.numero < $1.numero })
                ForEach(seriesOrdenadas) { serie in
                    FilaSerieView(
                        serie: serie,
                        descansoSegundos: registro.descansoSegundos,
                        alEliminar: {
                            eliminarSerie(serie)
                        }
                    )
                    Divider()
                }
                
                // Botón para agregar una nueva serie
                Button(action: agregarSerie) {
                    HStack(spacing: 6) {
                        Image(systemName: "plus.circle.fill")
                        Text("Agregar serie")
                            .fontWeight(.semibold)
                    }
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundColor(.blue)
                }
            }
        }
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
        .padding(.horizontal, 16)
    }
    
    // MARK: - Acciones
    private func agregarSerie() {
        let nuevoNumero = (registro.series.map { $0.numero }.max() ?? 0) + 1
        
        // Copiamos valores de la última serie si existe, para ahorrar tipeo
        let ultimaSerie = registro.series.sorted(by: { $0.numero < $1.numero }).last
        let pesoInicial = ultimaSerie?.peso ?? Decimal(0)
        let repsIniciales = ultimaSerie?.repeticiones ?? 10
        
        let nuevaSerie = Serie(
            numero: nuevoNumero,
            peso: pesoInicial,
            repeticiones: repsIniciales,
            completada: false,
            fechaCompletada: nil
        )
        contextualInsert(serie: nuevaSerie)
    }
    
    private func contextualInsert(serie: Serie) {
        modelContext.insert(serie)
        registro.series.append(serie)
    }
    
    private func eliminarSerie(_ serie: Serie) {
        if let idx = registro.series.firstIndex(where: { $0.id == serie.id }) {
            registro.series.remove(at: idx)
            modelContext.delete(serie)
            
            // Re-numerar series restantes
            let restantes = registro.series.sorted(by: { $0.numero < $1.numero })
            for (index, s) in restantes.enumerated() {
                s.numero = index + 1
            }
        }
    }
    
    private func eliminarRegistro() {
        modelContext.delete(registro)
    }
}
