import SwiftUI
import SwiftData

struct DetalleEntrenamientoView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    var entrenamiento: Entrenamiento
    var onRepetirSesion: ((Entrenamiento) -> Void)? = nil
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // MARK: - Tarjeta Resumen Principal
                VStack(spacing: 16) {
                    HStack {
                        Image(systemName: entrenamiento.division.icono)
                            .font(.system(size: 28))
                            .foregroundColor(.blue)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entrenamiento.division.rawValue)
                                .font(.title3.bold())
                            Text(Formatters.formatoFechaDia(entrenamiento.fechaInicio))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    
                    Divider()
                    
                    HStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("DURACIÓN")
                                .font(.caption2.bold())
                                .foregroundColor(.secondary)
                            Text(Formatters.formatoDuracion(minutos: entrenamiento.duracionMinutos))
                                .font(.headline)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("VOLUMEN TOTAL")
                                .font(.caption2.bold())
                                .foregroundColor(.secondary)
                            Text(Formatters.formatoVolumen(entrenamiento.volumenTotal))
                                .font(.headline)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("SERIES")
                                .font(.caption2.bold())
                                .foregroundColor(.secondary)
                            Text("\(entrenamiento.seriesCompletadasCount) hechas")
                                .font(.headline)
                        }
                    }
                }
                .padding(18)
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .padding(.horizontal)
                
                // MARK: - Desglose por Ejercicio
                VStack(alignment: .leading, spacing: 14) {
                    Text("Ejercicios Realizados")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    let registrosOrdenados = entrenamiento.registros.sorted { $0.orden < $1.orden }
                    ForEach(registrosOrdenados) { reg in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text(reg.ejercicio?.nombre ?? "Ejercicio")
                                    .font(.body.bold())
                                Spacer()
                                Text(Formatters.formatoVolumen(reg.volumenTotal))
                                    .font(.subheadline.bold())
                                    .foregroundColor(.blue)
                            }
                            
                            Divider()
                            
                            let seriesCompletadas = reg.series.filter { $0.completada }.sorted { $0.numero < $1.numero }
                            if seriesCompletadas.isEmpty {
                                Text("Sin series completadas")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            } else {
                                VStack(spacing: 6) {
                                    ForEach(seriesCompletadas) { s in
                                        HStack {
                                            Text("Serie \(s.numero)")
                                                .font(.caption.bold())
                                                .foregroundColor(.secondary)
                                            Spacer()
                                            Text("\(Formatters.formatoPeso(s.peso)) × \(s.repeticiones) reps")
                                                .font(.subheadline)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(14)
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .padding(.horizontal)
                    }
                }
                
                // MARK: - Botón para clonar y repetir esta sesión
                Button(action: clonarEstaSesion) {
                    HStack {
                        Image(systemName: "doc.on.doc.fill")
                        Text("Repetir esta rutina hoy")
                            .fontWeight(.bold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
            .padding(.vertical)
        }
        .navigationTitle("Detalle de Sesión")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func clonarEstaSesion() {
        if let nueva = EntrenamientoManager.repetirUltimoEntrenamiento(de: entrenamiento.division, context: modelContext) {
            dismiss()
            onRepetirSesion?(nueva)
        }
    }
}
