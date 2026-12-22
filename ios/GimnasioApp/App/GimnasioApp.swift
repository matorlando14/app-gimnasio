import SwiftUI
import SwiftData

@main
struct GimnasioApp: App {
    @StateObject private var cronometroManager: CronometroManager
    let sharedModelContainer: ModelContainer
    
    #if SCREENSHOT_MODE
    private let screenshotScene: ScreenshotScene?
    private let screenshotDemo: ScreenshotDemoContext?
    #endif
    
    @MainActor
    init() {
        #if SCREENSHOT_MODE
        if let scene = ScreenshotScene.current {
            let manager = CronometroManager(solicitarPermisos: false)
            if scene == .entrenamientoActivo {
                manager.configurarDemo(segundosRestantes: 75)
            }
            let demo = ScreenshotDemoData.crearContenedor(para: scene)
            _cronometroManager = StateObject(wrappedValue: manager)
            self.sharedModelContainer = demo.container
            self.screenshotScene = scene
            self.screenshotDemo = demo
            return
        }
        self.screenshotScene = nil
        self.screenshotDemo = nil
        #endif
        
        _cronometroManager = StateObject(wrappedValue: CronometroManager())
        self.sharedModelContainer = Self.crearModelContainerProduccion()
    }
    
    // Configuración centralizada de SwiftData con auto-seed
    private static func crearModelContainerProduccion() -> ModelContainer {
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
    }
    
    var body: some Scene {
        WindowGroup {
            #if SCREENSHOT_MODE
            if let scene = screenshotScene, let demo = screenshotDemo {
                ScreenshotRootView(scene: scene, demo: demo)
                    .environmentObject(cronometroManager)
            } else {
                MainTabView()
                    .environmentObject(cronometroManager)
            }
            #else
            MainTabView()
                .environmentObject(cronometroManager)
            #endif
        }
        .modelContainer(sharedModelContainer)
    }
}
