import SwiftUI
import SwiftData

struct DetalleEntrenamientoView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Bindable var entrenamiento: Entrenamiento
    var onRepetirSesion: ((Entrenamiento) -> Void)? = nil
    
    @State private var mostrarModalEdicion = false
    @State private var mostrarAlertaEliminar = false
    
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
                            HStack(spacing: 6) {
                                Text(Formatters.formatoFechaDia(entrenamiento.fechaInicio))
                                Text("•")
                                Text(entrenamiento.fechaInicio.formatted(date: .omitted, time: .shortened))
                            }
                            .font(.caption)
                            .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        // Botón de editar rápido
                        Button(action: { mostrarModalEdicion = true }) {
                            HStack(spacing: 4) {
                                Image(systemName: "pencil")
                                Text("Editar")
                            }
                            .font(.caption.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.blue.opacity(0.12))
                            .foregroundColor(.blue)
                            .clipShape(Capsule())
                        }
                    }
                    
                    if !entrenamiento.notas.isEmpty {
                        HStack {
                            Image(systemName: "note.text")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(entrenamiento.notas)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .italic()
                            Spacer()
                        }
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
                
                // MARK: - Acciones Inferiores
                VStack(spacing: 12) {
                    // Botón para clonar y repetir esta sesión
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
                    
                    // Botón para eliminar
                    Button(role: .destructive, action: { mostrarAlertaEliminar = true }) {
                        HStack {
                            Image(systemName: "trash")
                            Text("Eliminar este entrenamiento")
                        }
                        .font(.subheadline)
                        .foregroundColor(.red)
                        .padding(.vertical, 8)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
            .padding(.vertical)
        }
        .background(Color(UIColor.systemGroupedBackground))
        .navigationTitle("Detalle de Sesión")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button(action: { mostrarModalEdicion = true }) {
                        Label("Editar sesión", systemImage: "pencil")
                    }
                    
                    Divider()
                    
                    Button(role: .destructive, action: { mostrarAlertaEliminar = true }) {
                        Label("Eliminar sesión", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $mostrarModalEdicion) {
            EditarEntrenamientoSheet(entrenamiento: entrenamiento) {
                dismiss()
            }
        }
        .confirmationDialog(
            "¿Eliminar entrenamiento?",
            isPresented: $mostrarAlertaEliminar,
            titleVisibility: .visible
        ) {
            Button("Eliminar definitivamente", role: .destructive) {
                modelContext.delete(entrenamiento)
                try? modelContext.save()
                dismiss()
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Esta acción eliminará el entrenamiento y todos sus datos del historial.")
        }
    }
    
    private func clonarEstaSesion() {
        if let nueva = EntrenamientoManager.repetirUltimoEntrenamiento(de: entrenamiento.division, context: modelContext) {
            dismiss()
            onRepetirSesion?(nueva)
        }
    }
}
