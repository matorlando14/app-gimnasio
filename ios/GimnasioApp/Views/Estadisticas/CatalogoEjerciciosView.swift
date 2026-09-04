import SwiftUI
import SwiftData

struct CatalogoEjerciciosView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \Ejercicio.nombre) private var ejercicios: [Ejercicio]
    
    @State private var textoBusqueda: String = ""
    @State private var grupoSeleccionado: GrupoMuscular? = nil
    @State private var mostrarCrearModal: Bool = false
    
    // Form fields for new exercise
    @State private var nuevoNombre: String = ""
    @State private var nuevoGrupo: GrupoMuscular = .pecho
    @State private var nuevoDescanso: Int = 90
    
    private var ejerciciosFiltrados: [Ejercicio] {
        ejercicios.filter { ej in
            let textoMatch = textoBusqueda.isEmpty || ej.nombre.localizedCaseInsensitiveContains(textoBusqueda)
            let grupoMatch = grupoSeleccionado == nil || ej.grupoMuscular == grupoSeleccionado
            return textoMatch && grupoMatch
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
                
                // Lista de ejercicios con navegación a estadísticas
                if ejerciciosFiltrados.isEmpty {
                    ContentUnavailableView(
                        "Sin ejercicios encontrados",
                        systemImage: "dumbbell",
                        description: Text("No se encontraron ejercicios con ese criterio.")
                    )
                } else {
                    List {
                        ForEach(ejerciciosFiltrados) { ej in
                            NavigationLink(destination: EstadisticasEjercicioView(ejercicio: ej)) {
                                HStack(spacing: 12) {
                                    Image(systemName: ej.grupoMuscular.icono)
                                        .font(.title3)
                                        .foregroundColor(.blue)
                                        .frame(width: 38, height: 38)
                                        .background(Color.blue.opacity(0.1))
                                        .clipShape(Circle())
                                    
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(ejjNombre(ej))
                                            .font(.body.bold())
                                            .foregroundColor(.primary)
                                        
                                        HStack(spacing: 6) {
                                            Text(ej.grupoMuscular.rawValue)
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                            Text("•")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                            Text("\(ej.descansoSugeridoSegundos)s descanso")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chart.line.uptrend.xyaxis")
                                        .font(.caption)
                                        .foregroundColor(.blue.opacity(0.8))
                                }
                                .padding(.vertical, 2)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .searchable(text: $textoBusqueda, prompt: "Buscar por nombre...")
            .navigationTitle("Ejercicios & Progreso")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { mostrarCrearModal = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $mostrarCrearModal) {
                NavigationStack {
                    Form {
                        Section("Datos del Ejercicio") {
                            TextField("Nombre", text: $nuevoNombre)
                            Picker("Grupo Muscular", selection: $nuevoGrupo) {
                                ForEach(GrupoMuscular.allCases) { g in
                                    Text(g.rawValue).tag(g)
                                }
                            }
                            Picker("Descanso Sugerido", selection: $nuevoDescanso) {
                                Text("45 segundos").tag(45)
                                Text("60 segundos").tag(60)
                                Text("90 segundos").tag(90)
                                Text("120 segundos").tag(120)
                                Text("180 segundos").tag(180)
                            }
                        }
                    }
                    .navigationTitle("Nuevo Ejercicio")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancelar") { mostrarCrearModal = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Guardar") {
                                crearEjercicio()
                            }
                            .disabled(nuevoNombre.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                    }
                }
                .presentationDetents([.medium])
            }
        }
    }
    
    private func ejjNombre(_ ej: Ejercicio) -> String {
        return ej.nombre
    }
    
    private func crearEjercicio() {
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
        
        nuevoNombre = ""
        mostrarCrearModal = false
    }
}
