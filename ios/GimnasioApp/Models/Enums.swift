import Foundation

public enum DivisionMuscular: String, CaseIterable, Identifiable, Codable {
    case pechoTriceps = "Pecho y Tríceps"
    case espaldaBiceps = "Espalda y Bíceps"
    case piernasHombros = "Piernas y Hombros"
    case torso = "Torso"
    case pierna = "Pierna"
    case empuje = "Empuje (Push)"
    case traccion = "Tracción (Pull)"
    case fullBody = "Cuerpo Completo"
    
    public var id: String { rawValue }
    
    public var icono: String {
        switch self {
        case .pechoTriceps: return "figure.cross.training"
        case .espaldaBiceps: return "figure.rower"
        case .piernasHombros: return "figure.cooldown"
        case .torso: return "figure.arms.open"
        case .pierna: return "figure.run"
        case .empuje: return "arrow.up.forward.circle.fill"
        case .traccion: return "arrow.down.backward.circle.fill"
        case .fullBody: return "figure.strengthtraining.traditional"
        }
    }
}

public enum GrupoMuscular: String, CaseIterable, Identifiable, Codable {
    case pecho = "Pecho"
    case espalda = "Espalda"
    case piernas = "Piernas"
    case hombros = "Hombros"
    case biceps = "Bíceps"
    case triceps = "Tríceps"
    case core = "Abdomen & Core"
    case cuerpoCompleto = "Cuerpo Completo"
    
    public var id: String { rawValue }
    
    public var icono: String {
        switch self {
        case .pecho: return "flame.fill"
        case .espalda: return "waveform.path.ecg"
        case .piernas: return "figure.walk"
        case .hombros: return "shield.lefthalf.filled"
        case .biceps: return "dumbbell.fill"
        case .triceps: return "bolt.fill"
        case .core: return "circle.grid.cross.fill"
        case .cuerpoCompleto: return "figure.strengthtraining.traditional"
        }
    }
}
