import SwiftUI
import SwiftData

struct SelectorEjerciciosSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Bindable var entrenamiento: Entrenamiento
    
    @Query(sort: \Ejercicio.nombre) private var todosLosEjercicios: [Ejercicio]
    
    @State private var textoBusqueda: String = ""
    @State private var grupoSeleccionado: GrupoMuscular? = nil
    @State private var mostrarCrearEjercicio: Bool = false
    
    // Estados para crear nuevo ejercicio
    @State private var nuevoNombre: String = ""
    @State private var nuevoGrupo: GrupoMuscular = .pecho
    @State private var nuevoDescanso: Int = 90
    
    private var ejerciciosFiltrados: [Ejercicio] {
        todosLosEjercicios.filter { ejercicio in
            let coincideTexto = textoBusqueda.isEmpty || ejercicio.nombre.localizedCaseInsensitiveContains(textoBusqueda)
            let coincideGrupo = grupoSeleccionado == nil || ejercicio.grupoMuscular == grupoSeleccionado
            return coincideTexto && coincideGrupo
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Selector horizontal de grupos musculares
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Button(action: { grupoSeleccionado = nil }) {
                            Text("Todos")
                                .font(.subheadline)
                                .fontWeight(grupoSeleccionado == nil ? .bold : .regular)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 7)
                                .background(grupoSeleccionado == nil ? Color.blue : Color(UIColor.secondarySystemGroupedBackground))
                                .foregroundColor(grupoSeleccionado == nil ? .white : .primary)
                                .clipShape(Capsule())
                        }
                        
                        ForEach(GrupoMuscular.allCases) { grupo in
                            Button(action: { grupoSeleccionado = grupo }) {
                                HStack(spacing: 4) {
                                    Image(systemName: grupo.icono)
                                        .font(.caption)
                                    Text(grupo.rawValue)
                                        .font(.subheadline)
                                }
                                .fontWeight(grupoSeleccionado == grupo ? .bold : .regular)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 7)
                                .background(grupoSeleccionado == grupo ? Color.blue : Color(UIColor.secondarySystemGroupedBackground))
                                .foregroundColor(grupoSeleccionado == grupo ? .white : .primary)
                                .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                .background(Color(UIColor.systemGroupedBackground))
                
                // Lista de ejercicios
                if ejerciciosFiltrados.isEmpty {
                    ContentUnavailableView {
                        Label("Sin resultados", systemImage: "magnifyingglass")
                    } description: {
                        Text("No encontramos ejercicios con ese nombre o filtro.")
                    } actions: {
                        Button("+ Crear Ejercicio") {
                            mostrarCrearEjercicio = true
                        }
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    List {
                        ForEach(ejerciciosFiltrados) { ejercicio in
                            Button(action: {
                                seleccionarEjercicio(ejercicio)
                            }) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(ejercicio.nombre)
                                            .font(.body)
                                            .fontWeight(.medium)
                                            .foregroundColor(.primary)
                                        
                                        HStack(spacing: 6) {
                                            Text(ejercicio.grupoMuscular.rawValue)
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                            Text("•")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                            Text("\(ejercicio.descansoSugeridoSegundos)s descanso")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(.blue)
                                        .font(.title3)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .searchable(text: $textoBusqueda, prompt: "Buscar ejercicio...")
            .navigationTitle("Agregar Ejercicio")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { mostrarCrearEjercicio = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $mostrarCrearEjercicio) {
                NavigationStack {
                    Form {
                        Section("Información") {
                            TextField("Nombre del ejercicio", text: $nuevoNombre)
                            Picker("Grupo Muscular", selection: $nuevoGrupo) {
                                ForEach(GrupoMuscular.allCases) { g in
                                    Text(g.rawValue).tag(g)
                                }
                            }
                            Picker("Descanso Sugerido", selection: $nuevoDescanso) {
                                Text("45 seg").tag(45)
                                Text("60 seg").tag(60)
                                Text("90 seg").tag(90)
                                Text("120 seg").tag(120)
                                Text("180 seg").tag(180)
                            }
                        }
                    }
                    .navigationTitle("Nuevo Ejercicio")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancelar") { mostrarCrearEjercicio = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Guardar") {
                                guardarNuevoEjercicio()
                            }
                            .disabled(nuevoNombre.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                    }
                }
                .presentationDetents([.medium])
            }
        }
    }
    
    // MARK: - Acciones
    private func seleccionarEjercicio(_ ejercicio: Ejercicio) {
        let proximoOrden = (entrenamiento.registros.map { $0.orden }.max() ?? 0) + 1
        let nuevoRegistro = RegistroEjercicio(
            orden: proximoOrden,
            descansoSegundos: ejercicio.descansoSugeridoSegundos,
            ejercicio: ejercicio
        )
        modelContext.insert(nuevoRegistro)
        entrenamiento.registros.append(nuevoRegistro)
        
        // Creamos 3 series iniciales predeterminadas
        for num in 1...3 {
            let serie = Serie(
                numero: num,
                peso: 0,
                repeticiones: 10,
                completada: false,
                fechaCompletada: nil
            )
            modelContext.insert(serie)
            nuevoRegistro.series.append(serie)
        }
        
        dismiss()
    }
    
    private func guardarNuevoEjercicio() {
        let trimmed = nuevoNombre.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        
        let nuevo = Ejercicio(
            nombre: trimmed,
            grupoMuscular: nuevoGrupo,
            descansoSugeridoSegundos: nuevoDescanso,
            esPersonalizado: true
        )
        modelContext.insert(nuevo)
        try? modelContext.save()
        
        mostrarCrearEjercicio = false
        seleccionarEjercicio(nuevo)
    }
}
