import SwiftUI
import SwiftData
import UserNotifications

struct ConfiguracionView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query private var entrenamientos: [Entrenamiento]
    @Query private var ejercicios: [Ejercicio]
    
    @AppStorage("descansoDefault") private var descansoDefault: Int = 90
    @AppStorage("sonidoHabilitado") private var sonidoHabilitado: Bool = true
    @AppStorage("vibracionHabilitada") private var vibracionHabilitada: Bool = true
    
    @State private var estadoNotificaciones: String = "Verificando..."
    @State private var mostrarAlertaRestablecer = false
    
    var body: some View {
        NavigationStack {
            Form {
                // MARK: - Sección Descanso y Temporizador
                Section("Temporizador de Descanso") {
                    Picker("Descanso por defecto", selection: $descansoDefault) {
                        Text("45 segundos").tag(45)
                        Text("60 segundos (1 min)").tag(60)
                        Text("90 segundos (1.5 min)").tag(90)
                        Text("120 segundos (2 min)").tag(120)
                        Text("180 segundos (3 min)").tag(180)
                    }
                    
                    Toggle("Efectos de sonido", isOn: $sonidoHabilitado)
                    Toggle("Vibración háptica", isOn: $vibracionHabilitada)
                }
                
                // MARK: - Notificaciones
                Section("Notificaciones en Segundo Plano") {
                    HStack {
                        Text("Permiso de alertas")
                        Spacer()
                        Text(estadoNotificaciones)
                            .foregroundColor(.secondary)
                    }
                    
                    Button("Verificar o solicitar permisos") {
                        solicitarPermisos()
                    }
                }
                
                // MARK: - Resumen de Datos
                Section("Base de Datos SwiftData") {
                    HStack {
                        Text("Entrenamientos guardados")
                        Spacer()
                        Text("\(entrenamientos.count)")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Ejercicios en catálogo")
                        Spacer()
                        Text("\(ejercicios.count)")
                            .foregroundColor(.secondary)
                    }
                    
                    Button("Restablecer catálogo base") {
                        mostrarAlertaRestablecer = true
                    }
                    .foregroundColor(.blue)
                }
                
                // MARK: - Info de la App
                Section("Acerca de GimnasioApp") {
                    HStack {
                        Text("Versión")
                        Spacer()
                        Text("1.0.0 (Build 1)")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Modo de almacenamiento")
                        Spacer()
                        Text("100% Offline-First")
                            .foregroundColor(.secondary)
                    }
                    
                    Text("Tus rutinas, pesos y tiempos se guardan de forma privada y local en tu dispositivo mediante SwiftData.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Ajustes")
            .onAppear(perform: consultarPermisos)
            .confirmationDialog(
                "¿Restablecer catálogo base?",
                isPresented: $mostrarAlertaRestablecer,
                titleVisibility: .visible
            ) {
                Button("Restablecer", role: .destructive) {
                    restablecerCatalogo()
                }
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Se volverán a agregar los ejercicios predefinidos si fueron eliminados.")
            }
        }
    }
    
    private func consultarPermisos() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                switch settings.authorizationStatus {
                case .authorized, .provisional:
                    estadoNotificaciones = "Habilitadas"
                case .denied:
                    estadoNotificaciones = "Denegadas (ir a Ajustes de iOS)"
                case .notDetermined:
                    estadoNotificaciones = "No solicitadas"
                @unknown default:
                    estadoNotificaciones = "Desconocido"
                }
            }
        }
    }
    
    private func solicitarPermisos() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in
            consultarPermisos()
        }
    }
    
    private func restablecerCatalogo() {
        let nombresExistentes = Set(ejercicios.map { $0.nombre })
        for item in SeedData.ejerciciosIniciales {
            if !nombresExistentes.contains(item.nombre) {
                let ej = Ejercicio(
                    nombre: item.nombre,
                    grupoMuscular: item.grupo,
                    descansoSugeridoSegundos: item.descanso
                )
                modelContext.insert(ej)
            }
        }
        try? modelContext.save()
    }
}
