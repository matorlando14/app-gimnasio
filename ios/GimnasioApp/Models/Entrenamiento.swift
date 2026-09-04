import Foundation
import SwiftData

@Model
final class Entrenamiento: Identifiable {
    @Attribute(.unique) var id: UUID
    var fechaInicio: Date
    var fechaFin: Date?
    var completado: Bool
    var divisionRaw: String
    var notas: String
    
    @Relationship(deleteRule: .cascade, inverse: \RegistroEjercicio.entrenamiento)
    var registros: [RegistroEjercicio]
    
    var division: DivisionMuscular {
        get {
            DivisionMuscular(rawValue: divisionRaw) ?? .fullBody
        }
        set {
            divisionRaw = newValue.rawValue
        }
    }
    
    init(
        id: UUID = UUID(),
        division: DivisionMuscular = .fullBody,
        fechaInicio: Date = Date(),
        fechaFin: Date? = nil,
        completado: Bool = false,
        notas: String = ""
    ) {
        self.id = id
        self.divisionRaw = division.rawValue
        self.fechaInicio = fechaInicio
        self.fechaFin = fechaFin
        self.completado = completado
        self.notas = notas
        self.registros = []
    }
    
    // MARK: - Propiedades Computadas
    var duracionMinutos: Int {
        let fin = fechaFin ?? Date()
        let interval = fin.timeIntervalSince(fechaInicio)
        return max(1, Int(interval / 60))
    }
    
    var volumenTotal: Double {
        registros.reduce(0.0) { $0 + $1.volumenTotal }
    }
    
    var seriesCompletadasCount: Int {
        registros.reduce(0) { $0 + $1.seriesCompletadas.count }
    }
    
    var totalSeriesCount: Int {
        registros.reduce(0) { $0 + $1.series.count }
    }
}
