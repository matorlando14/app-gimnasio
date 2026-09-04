import SwiftUI
import SwiftData

@main
struct GimnasioApp: App {
    @StateObject private var cronometroManager = CronometroManager()
    
    // Configuración centralizada de SwiftData con auto-seed
    let sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Entrenamiento.self,
            RegistroEjercicio.self,
            Serie.self,
            Ejercicio.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            
            // Auto-sembrado inicial del catálogo de ejercicios
            let context = container.mainContext
            let descriptor = FetchDescriptor<Ejercicio>()
            let count = (try? context.fetchCount(descriptor)) ?? 0
            
            if count == 0 {
                for item in SeedData.ejerciciosIniciales {
                    let ejercicio = Ejercicio(
                        nombre: item.nombre,
                        grupoMuscular: item.grupo,
                        descansoSugeridoSegundos: item.descanso
                    )
                    context.insert(ejercicio)
                }
                try? context.save()
            }
            
            return container
        } catch {
            fatalError("No se pudo inicializar el ModelContainer de SwiftData: \(error)")
        }
    }()
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(cronometroManager)
        }
        .modelContainer(sharedModelContainer)
    }
}
