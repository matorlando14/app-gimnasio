#if SCREENSHOT_MODE
import SwiftUI
import SwiftData

enum ScreenshotScene: String {
    case dashboard = "01-dashboard"
    case entrenamientoActivo = "02-entrenamiento-activo"
    case progresoCharts = "03-progreso-charts"
    case historial = "04-historial"
    case seleccionDivision = "05-seleccion-division"
    
    static var current: ScreenshotScene? {
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "-SCREENSHOT_SCENE"),
              args.indices.contains(index + 1) else {
            return nil
        }
        return ScreenshotScene(rawValue: args[index + 1])
    }
}

struct ScreenshotDemoContext {
    let container: ModelContainer
    let sesionActiva: Entrenamiento?
    let ejercicioDestacado: Ejercicio?
}

@MainActor
enum ScreenshotDemoData {
    private static func dec(_ value: String) -> Decimal {
        Decimal(string: value) ?? 0
    }
    
    private static func fechaHace(dias: Int, hora: Int = 18, minuto: Int = 30) -> Date {
        let calendar = Calendar.current
        let base = calendar.date(byAdding: .day, value: -dias, to: Date()) ?? Date()
        return calendar.date(bySettingHour: hora, minute: minuto, second: 0, of: base) ?? base
    }
    
    private static func agregarRegistro(
        a sesion: Entrenamiento,
        orden: Int,
        nombreEjercicio: String,
        ejercicios: [String: Ejercicio],
        series: [(peso: String, reps: Int, completada: Bool)],
        context: ModelContext
    ) {
        guard let ejercicio = ejercicios[nombreEjercicio] else { return }
        let registro = RegistroEjercicio(
            orden: orden,
            descansoSegundos: ejercicio.descansoSugeridoSegundos,
            ejercicio: ejercicio
        )
        context.insert(registro)
        sesion.registros.append(registro)
        
        for (idx, s) in series.enumerated() {
            let serie = Serie(
                numero: idx + 1,
                peso: dec(s.peso),
                repeticiones: s.reps,
                completada: s.completada,
                fechaCompletada: s.completada ? sesion.fechaInicio.addingTimeInterval(TimeInterval((orden * 10 + idx * 2) * 60)) : nil
            )
            context.insert(serie)
            registro.series.append(serie)
        }
    }
    
    static func crearContenedor(para scene: ScreenshotScene) -> ScreenshotDemoContext {
        let schema = Schema([
            Entrenamiento.self,
            RegistroEjercicio.self,
            Serie.self,
            Ejercicio.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container: ModelContainer
        do {
            container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("No se pudo crear el ModelContainer de demo: \(error)")
        }
        
        let context = container.mainContext
        var ejerciciosPorNombre: [String: Ejercicio] = [:]
        for item in SeedData.ejerciciosIniciales {
            let ej = Ejercicio(
                nombre: item.nombre,
                grupoMuscular: item.grupo,
                descansoSugeridoSegundos: item.descanso
            )
            context.insert(ej)
            ejerciciosPorNombre[item.nombre] = ej
        }
        
        // 5 sesiones completadas de Pecho y Tríceps con sobrecarga progresiva
        let sesionesPecho: [(dias: Int, durMin: Int, banca: [(String, Int)], inclinado: [(String, Int)], aperturas: [(String, Int)], triceps: [(String, Int)])] = [
            (
                29, 54,
                [("67.5", 10), ("70", 8), ("70", 8)],
                [("22.5", 10), ("22.5", 9), ("22.5", 8)],
                [("12.5", 12), ("12.5", 12), ("12.5", 10)],
                [("20", 12), ("20", 11), ("20", 10)]
            ),
            (
                22, 56,
                [("70", 10), ("72.5", 8), ("72.5", 8)],
                [("22.5", 10), ("25", 9), ("25", 8)],
                [("12.5", 12), ("15", 11), ("15", 10)],
                [("22.5", 12), ("22.5", 10), ("22.5", 10)]
            ),
            (
                15, 57,
                [("72.5", 10), ("75", 9), ("75", 8)],
                [("25", 10), ("25", 9), ("25", 8)],
                [("15", 12), ("15", 11), ("15", 10)],
                [("22.5", 12), ("25", 10), ("25", 10)]
            ),
            (
                8, 60,
                [("75", 10), ("77.5", 9), ("77.5", 8)],
                [("25", 10), ("27.5", 9), ("27.5", 8)],
                [("15", 12), ("17.5", 10), ("17.5", 10)],
                [("25", 12), ("25", 11), ("25", 10)]
            ),
            (
                2, 58,
                [("77.5", 10), ("80", 9), ("80", 8)],
                [("27.5", 10), ("27.5", 9), ("27.5", 8)],
                [("17.5", 12), ("17.5", 11), ("17.5", 10)],
                [("25", 12), ("27.5", 10), ("27.5", 10)]
            )
        ]
        
        for s in sesionesPecho {
            let inicio = fechaHace(dias: s.dias, hora: 18, minuto: 30)
            let sesion = Entrenamiento(
                division: .pechoTriceps,
                fechaInicio: inicio,
                fechaFin: inicio.addingTimeInterval(TimeInterval(s.durMin * 60)),
                completado: true,
                notas: "Buen ritmo en series efectivas"
            )
            context.insert(sesion)
            agregarRegistro(a: sesion, orden: 1, nombreEjercicio: "Press de Banca Plano con Barra", ejercicios: ejerciciosPorNombre, series: s.banca.map { ($0.0, $0.1, true) }, context: context)
            agregarRegistro(a: sesion, orden: 2, nombreEjercicio: "Press Inclinado con Mancuernas", ejercicios: ejerciciosPorNombre, series: s.inclinado.map { ($0.0, $0.1, true) }, context: context)
            agregarRegistro(a: sesion, orden: 3, nombreEjercicio: "Aperturas en Polea (Cruces)", ejercicios: ejerciciosPorNombre, series: s.aperturas.map { ($0.0, $0.1, true) }, context: context)
            agregarRegistro(a: sesion, orden: 4, nombreEjercicio: "Extensión de Tríceps en Polea con Cuerda", ejercicios: ejerciciosPorNombre, series: s.triceps.map { ($0.0, $0.1, true) }, context: context)
        }
        
        // Sesiones adicionales de la semana y semanas previas
        let espalda1Inicio = fechaHace(dias: 1, hora: 19, minuto: 0)
        let espalda1 = Entrenamiento(
            division: .espaldaBiceps,
            fechaInicio: espalda1Inicio,
            fechaFin: espalda1Inicio.addingTimeInterval(62 * 60),
            completado: true
        )
        context.insert(espalda1)
        agregarRegistro(a: espalda1, orden: 1, nombreEjercicio: "Dominadas (Pronas/Neutras)", ejercicios: ejerciciosPorNombre, series: [("10", 8, true), ("10", 8, true), ("10", 7, true)], context: context)
        agregarRegistro(a: espalda1, orden: 2, nombreEjercicio: "Remo con Barra Pendlay", ejercicios: ejerciciosPorNombre, series: [("70", 10, true), ("72.5", 9, true), ("72.5", 8, true)], context: context)
        agregarRegistro(a: espalda1, orden: 3, nombreEjercicio: "Jalón al Pecho en Polea", ejercicios: ejerciciosPorNombre, series: [("60", 12, true), ("62.5", 10, true), ("62.5", 10, true)], context: context)
        agregarRegistro(a: espalda1, orden: 4, nombreEjercicio: "Curl con Barra Z de Pie", ejercicios: ejerciciosPorNombre, series: [("32.5", 10, true), ("32.5", 9, true), ("30", 10, true)], context: context)
        
        let pierna1Inicio = fechaHace(dias: 4, hora: 18, minuto: 15)
        let pierna1 = Entrenamiento(
            division: .piernasHombros,
            fechaInicio: pierna1Inicio,
            fechaFin: pierna1Inicio.addingTimeInterval(58 * 60),
            completado: true
        )
        context.insert(pierna1)
        agregarRegistro(a: pierna1, orden: 1, nombreEjercicio: "Sentadilla Trasera con Barra", ejercicios: ejerciciosPorNombre, series: [("95", 8, true), ("100", 8, true), ("100", 6, true)], context: context)
        agregarRegistro(a: pierna1, orden: 2, nombreEjercicio: "Prensa de Piernas 45°", ejercicios: ejerciciosPorNombre, series: [("160", 12, true), ("180", 10, true), ("180", 10, true)], context: context)
        agregarRegistro(a: pierna1, orden: 3, nombreEjercicio: "Press Militar con Barra de Pie", ejercicios: ejerciciosPorNombre, series: [("45", 10, true), ("47.5", 8, true), ("47.5", 8, true)], context: context)
        agregarRegistro(a: pierna1, orden: 4, nombreEjercicio: "Vuelos Laterales con Mancuernas", ejercicios: ejerciciosPorNombre, series: [("12.5", 14, true), ("12.5", 12, true), ("12.5", 12, true)], context: context)
        
        let torsoInicio = fechaHace(dias: 6, hora: 17, minuto: 45)
        let torso = Entrenamiento(
            division: .torso,
            fechaInicio: torsoInicio,
            fechaFin: torsoInicio.addingTimeInterval(52 * 60),
            completado: true
        )
        context.insert(torso)
        agregarRegistro(a: torso, orden: 1, nombreEjercicio: "Press en Máquina Hammer", ejercicios: ejerciciosPorNombre, series: [("65", 10, true), ("70", 9, true), ("70", 8, true)], context: context)
        agregarRegistro(a: torso, orden: 2, nombreEjercicio: "Remo Gironda (Polea Baja)", ejercicios: ejerciciosPorNombre, series: [("60", 12, true), ("65", 10, true), ("65", 10, true)], context: context)
        agregarRegistro(a: torso, orden: 3, nombreEjercicio: "Press Arnold con Mancuernas", ejercicios: ejerciciosPorNombre, series: [("20", 10, true), ("20", 10, true), ("20", 9, true)], context: context)
        agregarRegistro(a: torso, orden: 4, nombreEjercicio: "Press Francés con Barra Z", ejercicios: ejerciciosPorNombre, series: [("27.5", 12, true), ("30", 10, true), ("30", 9, true)], context: context)
        
        let pierna2Inicio = fechaHace(dias: 11, hora: 18, minuto: 40)
        let pierna2 = Entrenamiento(
            division: .piernasHombros,
            fechaInicio: pierna2Inicio,
            fechaFin: pierna2Inicio.addingTimeInterval(64 * 60),
            completado: true
        )
        context.insert(pierna2)
        agregarRegistro(a: pierna2, orden: 1, nombreEjercicio: "Sentadilla Trasera con Barra", ejercicios: ejerciciosPorNombre, series: [("90", 8, true), ("95", 8, true), ("95", 7, true)], context: context)
        agregarRegistro(a: pierna2, orden: 2, nombreEjercicio: "Prensa de Piernas 45°", ejercicios: ejerciciosPorNombre, series: [("160", 10, true), ("170", 10, true), ("170", 10, true)], context: context)
        agregarRegistro(a: pierna2, orden: 3, nombreEjercicio: "Press Militar con Barra de Pie", ejercicios: ejerciciosPorNombre, series: [("42.5", 10, true), ("45", 8, true), ("45", 8, true)], context: context)
        agregarRegistro(a: pierna2, orden: 4, nombreEjercicio: "Vuelos Laterales con Mancuernas", ejercicios: ejerciciosPorNombre, series: [("10", 15, true), ("12.5", 12, true), ("12.5", 12, true)], context: context)
        
        let espalda2Inicio = fechaHace(dias: 13, hora: 19, minuto: 10)
        let espalda2 = Entrenamiento(
            division: .espaldaBiceps,
            fechaInicio: espalda2Inicio,
            fechaFin: espalda2Inicio.addingTimeInterval(55 * 60),
            completado: true
        )
        context.insert(espalda2)
        agregarRegistro(a: espalda2, orden: 1, nombreEjercicio: "Dominadas (Pronas/Neutras)", ejercicios: ejerciciosPorNombre, series: [("5", 10, true), ("7.5", 8, true), ("7.5", 8, true)], context: context)
        agregarRegistro(a: espalda2, orden: 2, nombreEjercicio: "Remo con Barra Pendlay", ejercicios: ejerciciosPorNombre, series: [("67.5", 10, true), ("70", 8, true), ("70", 8, true)], context: context)
        agregarRegistro(a: espalda2, orden: 3, nombreEjercicio: "Jalón al Pecho en Polea", ejercicios: ejerciciosPorNombre, series: [("57.5", 12, true), ("60", 10, true), ("60", 10, true)], context: context)
        agregarRegistro(a: espalda2, orden: 4, nombreEjercicio: "Curl con Barra Z de Pie", ejercicios: ejerciciosPorNombre, series: [("30", 10, true), ("32.5", 8, true), ("30", 9, true)], context: context)
        
        // Sesión en curso solo para la captura de entrenamiento activo
        var sesionActiva: Entrenamiento? = nil
        if scene == .entrenamientoActivo {
            let activa = Entrenamiento(
                division: .pechoTriceps,
                fechaInicio: Date().addingTimeInterval(-38 * 60),
                fechaFin: nil,
                completado: false
            )
            context.insert(activa)
            agregarRegistro(
                a: activa,
                orden: 1,
                nombreEjercicio: "Press de Banca Plano con Barra",
                ejercicios: ejerciciosPorNombre,
                series: [("80", 10, true), ("82.5", 8, true), ("82.5", 8, false)],
                context: context
            )
            agregarRegistro(
                a: activa,
                orden: 2,
                nombreEjercicio: "Press Inclinado con Mancuernas",
                ejercicios: ejerciciosPorNombre,
                series: [("30", 10, false), ("30", 9, false), ("30", 8, false)],
                context: context
            )
            sesionActiva = activa
        }
        
        try? context.save()
        
        return ScreenshotDemoContext(
            container: container,
            sesionActiva: sesionActiva,
            ejercicioDestacado: ejerciciosPorNombre["Press de Banca Plano con Barra"]
        )
    }
}

struct ScreenshotRootView: View {
    let scene: ScreenshotScene
    let demo: ScreenshotDemoContext
    
    var body: some View {
        Group {
            switch scene {
            case .dashboard:
                MainTabView(tabInicial: 0)
            case .entrenamientoActivo:
                if let activa = demo.sesionActiva {
                    NavigationStack {
                        EntrenamientoActivoView(entrenamiento: activa)
                    }
                } else {
                    MainTabView(tabInicial: 0)
                }
            case .progresoCharts:
                if let ejercicio = demo.ejercicioDestacado {
                    TabView(selection: .constant(2)) {
                        Color(UIColor.systemGroupedBackground)
                            .tabItem {
                                Label("Entrenar", systemImage: "figure.strengthtraining.traditional")
                            }
                            .tag(0)
                        
                        Color(UIColor.systemGroupedBackground)
                            .tabItem {
                                Label("Historial", systemImage: "calendar.badge.clock")
                            }
                            .tag(1)
                        
                        NavigationStack {
                            EstadisticasEjercicioView(ejercicio: ejercicio)
                        }
                        .tabItem {
                            Label("Ejercicios", systemImage: "chart.line.uptrend.xyaxis")
                        }
                        .tag(2)
                        
                        Color(UIColor.systemGroupedBackground)
                            .tabItem {
                                Label("Ajustes", systemImage: "gearshape.fill")
                            }
                            .tag(3)
                    }
                } else {
                    MainTabView(tabInicial: 2)
                }
            case .historial:
                MainTabView(tabInicial: 1)
            case .seleccionDivision:
                DashboardView()
                    .sheet(isPresented: .constant(true)) {
                        SeleccionDivisionView()
                    }
            }
        }
        .environment(\.locale, Locale(identifier: "es_AR"))
    }
}
#endif
