import SwiftUI
import SwiftData

struct EditarEntrenamientoSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Bindable var entrenamiento: Entrenamiento
    var alEliminarSesion: (() -> Void)? = nil
    
    @State private var mostrarSelectorEjercicios = false
    @State private var mostrarConfirmacionEliminar = false
    
    var body: some View {
        NavigationStack {
            Form {
                // MARK: - Fecha y Hora de la Sesión
                Section("Fecha y Duración") {
                    DatePicker(
                        "Fecha de inicio",
                        selection: $entrenamiento.fechaInicio,
                        in: ...Date(),
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    
                    DatePicker(
                        "Fecha de finalización",
                        selection: Binding(
                            get: { entrenamiento.fechaFin ?? entrenamiento.fechaInicio },
                            set: { entrenamiento.fechaFin = $0 }
                        ),
                        in: entrenamiento.fechaInicio...,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                }
                
                // MARK: - Clasificación y Notas
                Section("Clasificación") {
                    Picker("División Muscular", selection: $entrenamiento.division) {
                        ForEach(DivisionMuscular.allCases) { div in
                            Text(div.rawValue).tag(div)
                        }
                    }
                    
                    TextField("Notas u observaciones...", text: $entrenamiento.notas)
                }
                
                // MARK: - Ejercicios y Series
                let registrosOrdenados = entrenamiento.registros.sorted { $0.orden < $1.orden }
                ForEach(registrosOrdenados) { reg in
                    Section {
                        let seriesOrdenadas = reg.series.sorted { $0.numero < $1.numero }
                        ForEach(seriesOrdenadas) { serie in
                            FilaEdicionSerieView(serie: serie) {
                                eliminarSerie(serie, de: reg)
                            }
                        }
                        
                        Button(action: {
                            agregarSerie(a: reg)
                        }) {
                            Label("Agregar serie", systemImage: "plus.circle")
                                .font(.subheadline)
                        }
                    } header: {
                        HStack {
                            Text(reg.ejercicio?.nombre ?? "Ejercicio")
                                .font(.subheadline.bold())
                                .foregroundColor(.primary)
                            Spacer()
                            Button(role: .destructive) {
                                eliminarRegistro(reg)
                            } label: {
                                Image(systemName: "trash")
                                    .font(.caption)
                                    .foregroundColor(.red)
                            }
                        }
                    }
                }
                
                // Botón para incorporar otro ejercicio a esta sesión
                Section {
                    Button(action: { mostrarSelectorEjercicios = true }) {
                        Label("Agregar ejercicio a la sesión", systemImage: "plus")
                            .fontWeight(.medium)
                    }
                }
                
                // MARK: - Zona Destructiva
                Section {
                    Button(role: .destructive) {
                        mostrarConfirmacionEliminar = true
                    } label: {
                        HStack {
                            Spacer()
                            Label("Eliminar este entrenamiento", systemImage: "trash.fill")
                                .foregroundColor(.red)
                            Spacer()
                        }
                    }
                }
            }
            .scrollDismissesKeyboard(.immediately)
            .conBotonListoTeclado()
            .navigationTitle("Editar Sesión")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        try? modelContext.save()
                        dismiss()
                    }
                    .bold()
                }
            }
            .sheet(isPresented: $mostrarSelectorEjercicios) {
                SelectorEjerciciosSheet(entrenamiento: entrenamiento)
            }
            .confirmationDialog(
                "¿Eliminar entrenamiento?",
                isPresented: $mostrarConfirmacionEliminar,
                titleVisibility: .visible
            ) {
                Button("Eliminar definitivamente", role: .destructive) {
                    modelContext.delete(entrenamiento)
                    try? modelContext.save()
                    dismiss()
                    alEliminarSesion?()
                }
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Esta acción eliminará el entrenamiento y sus series del historial de forma permanente.")
            }
        }
    }
    
    // MARK: - Acciones Internas
    private func agregarSerie(a reg: RegistroEjercicio) {
        let nuevoNumero = (reg.series.map { $0.numero }.max() ?? 0) + 1
        let ultima = reg.series.sorted(by: { $0.numero < $1.numero }).last
        let peso = ultima?.peso ?? Decimal(0)
        let reps = ultima?.repeticiones ?? 10
        
        let serie = Serie(
            numero: nuevoNumero,
            peso: peso,
            repeticiones: reps,
            completada: true,
            fechaCompletada: entrenamiento.fechaInicio
        )
        modelContext.insert(serie)
        reg.series.append(serie)
    }
    
    private func eliminarSerie(_ serie: Serie, de reg: RegistroEjercicio) {
        if let idx = reg.series.firstIndex(where: { $0.id == serie.id }) {
            reg.series.remove(at: idx)
            modelContext.delete(serie)
            
            // Re-numerar series
            let restantes = reg.series.sorted(by: { $0.numero < $1.numero })
            for (index, s) in restantes.enumerated() {
                s.numero = index + 1
            }
        }
    }
    
    private func eliminarRegistro(_ reg: RegistroEjercicio) {
        if let idx = entrenamiento.registros.firstIndex(where: { $0.id == reg.id }) {
            entrenamiento.registros.remove(at: idx)
            modelContext.delete(reg)
        }
    }
}

// MARK: - Fila Compacta para Edición de Serie
private struct FilaEdicionSerieView: View {
    @Bindable var serie: Serie
    var alEliminar: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Text("S\(serie.numero)")
                .font(.caption.bold())
                .foregroundColor(.secondary)
                .frame(width: 28, alignment: .leading)
            
            // Peso
            HStack(spacing: 2) {
                TextField("0", value: $serie.peso, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.center)
                    .frame(width: 60, height: 32)
                    .background(Color(UIColor.systemGray6))
                    .cornerRadius(6)
                Text("kg")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Repeticiones
            HStack(spacing: 2) {
                TextField("0", value: $serie.repeticiones, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .frame(width: 50, height: 32)
                    .background(Color(UIColor.systemGray6))
                    .cornerRadius(6)
                Text("reps")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Checkmark de completada
            Button(action: { serie.completada.toggle() }) {
                Image(systemName: serie.completada ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(serie.completada ? .green : .gray)
                    .font(.title3)
            }
            .buttonStyle(.borderless)
            
            // Eliminar serie
            Button(action: alEliminar) {
                Image(systemName: "minus.circle.fill")
                    .foregroundColor(.red.opacity(0.8))
                    .font(.body)
            }
            .buttonStyle(.borderless)
        }
        .padding(.vertical, 2)
    }
}
