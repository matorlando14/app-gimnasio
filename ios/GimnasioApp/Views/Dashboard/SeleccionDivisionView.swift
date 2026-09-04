import SwiftUI
import SwiftData

struct SeleccionDivisionView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    // Traemos el historial para detectar si hay rutinas previas de cada división
    @Query private var historial: [Entrenamiento]
    
    var onIniciarEntrenamiento: ((Entrenamiento) -> Void)? = nil
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(DivisionMuscular.allCases) { division in
                    Section {
                        // Botón 1: Iniciar desde cero
                        Button(action: {
                            iniciarEnBlanco(division)
                        }) {
                            HStack {
                                Label("Iniciar desde cero", systemImage: "plus.circle")
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        // Botón 2: Copiar el último (Solo aparece si hay historial)
                        if tieneHistorial(de: division) {
                            Button(action: {
                                copiarUltimo(division)
                            }) {
                                HStack {
                                    Label("Repetir último entrenamiento", systemImage: "doc.on.doc.fill")
                                        .foregroundColor(.blue)
                                        .fontWeight(.semibold)
                                    Spacer()
                                    Image(systemName: "arrow.right.circle.fill")
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                    } header: {
                        HStack(spacing: 8) {
                            Image(systemName: division.icono)
                                .foregroundColor(.blue)
                            Text(division.rawValue)
                                .font(.headline)
                        }
                    }
                }
            }
            .navigationTitle("¿Qué toca hoy?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    // MARK: - Lógica Auxiliar
    private func tieneHistorial(de division: DivisionMuscular) -> Bool {
        historial.contains { $0.division == division && $0.completado }
    }
    
    private func iniciarEnBlanco(_ division: DivisionMuscular) {
        let nuevaSesion = Entrenamiento(division: division)
        modelContext.insert(nuevaSesion)
        try? modelContext.save()
        
        dismiss()
        onIniciarEntrenamiento?(nuevaSesion)
    }
    
    private func copiarUltimo(_ division: DivisionMuscular) {
        if let nuevaSesion = EntrenamientoManager.repetirUltimoEntrenamiento(de: division, context: modelContext) {
            dismiss()
            onIniciarEntrenamiento?(nuevaSesion)
        } else {
            iniciarEnBlanco(division)
        }
    }
}
