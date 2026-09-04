import Foundation

struct SeedData {
    static let ejerciciosIniciales: [(nombre: String, grupo: GrupoMuscular, descanso: Int)] = [
        // Pecho
        ("Press de Banca Plano con Barra", .pecho, 120),
        ("Press Inclinado con Mancuernas", .pecho, 90),
        ("Aperturas en Polea (Cruces)", .pecho, 60),
        ("Fondos en Paralelas (Pecho)", .pecho, 90),
        ("Pec Deck (Contractora)", .pecho, 60),
        ("Press en Máquina Hammer", .pecho, 90),
        
        // Espalda
        ("Dominadas (Pronas/Neutras)", .espalda, 120),
        ("Remo con Barra Pendlay", .espalda, 120),
        ("Jalón al Pecho en Polea", .espalda, 90),
        ("Remo Gironda (Polea Baja)", .espalda, 90),
        ("Remo Unilateral con Mancuerna", .espalda, 90),
        ("Pull-over en Polea Alta", .espalda, 60),
        
        // Piernas
        ("Sentadilla Trasera con Barra", .piernas, 150),
        ("Prensa de Piernas 45°", .piernas, 120),
        ("Sillón de Cuádriceps (Extensiones)", .piernas, 60),
        ("Curl Femoral Tumbado", .piernas, 60),
        ("Peso Muerto Rumano", .piernas, 120),
        ("Hip Thrust con Barra", .piernas, 120),
        ("Elevación de Talones (Gemelos)", .piernas, 60),
        
        // Hombros
        ("Press Militar con Barra de Pie", .hombros, 120),
        ("Vuelos Laterales con Mancuernas", .hombros, 60),
        ("Pájaros en Polea (Deltoides Posterior)", .hombros, 60),
        ("Press Arnold con Mancuernas", .hombros, 90),
        ("Face Pull en Polea Alta", .hombros, 60),
        
        // Bíceps
        ("Curl con Barra Z de Pie", .biceps, 90),
        ("Curl Martillo con Mancuernas", .biceps, 60),
        ("Curl en Banco Scott", .biceps, 60),
        ("Curl en Polea Baja", .biceps, 60),
        ("Curl Inclinado con Mancuernas", .biceps, 60),
        
        // Tríceps
        ("Extensión de Tríceps en Polea con Cuerda", .triceps, 60),
        ("Press Francés con Barra Z", .triceps, 90),
        ("Fondos entre Bancos", .triceps, 60),
        ("Press de Banca Agarre Estrecho", .triceps, 90),
        ("Patada de Tríceps en Polea", .triceps, 60),
        
        // Core / Abdomen
        ("Crunch en Polea Alta", .core, 60),
        ("Elevación de Piernas Colgado", .core, 60),
        ("Plancha Abdominal Isométrica", .core, 60),
        ("Rueda Abdominal", .core, 60)
    ]
}
