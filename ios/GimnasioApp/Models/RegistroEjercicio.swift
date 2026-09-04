import Foundation
import SwiftData

@Model
final class RegistroEjercicio: Identifiable {
    @Attribute(.unique) var id: UUID
    var orden: Int
    var descansoSegundos: Int
    
    @Relationship(deleteRule: .nullify)
    var ejercicio: Ejercicio?
    
    var entrenamiento: Entrenamiento?
    
    @Relationship(deleteRule: .cascade, inverse: \Serie.registro)
    var series: [Serie]
    
    init(
        id: UUID = UUID(),
        orden: Int = 0,
        descansoSegundos: Int = 90,
        ejercicio: Ejercicio? = nil
    ) {
        self.id = id
        self.orden = orden
        self.descansoSegundos = descansoSegundos
        self.ejercicio = ejercicio
        self.series = []
    }
    
    // MARK: - Propiedades Computadas de Utilidad
    var seriesCompletadas: [Serie] {
        series.filter { $0.completada }
    }
    
    var volumenTotal: Double {
        series.filter { $0.completada }.reduce(0.0) { sum, s in
            let pesoDouble = NSDecimalNumber(decimal: s.peso).doubleValue
            return sum + (pesoDouble * Double(s.repeticiones))
        }
    }
    
    var pesoMaximo: Double {
        series.filter { $0.completada }
            .map { NSDecimalNumber(decimal: $0.peso).doubleValue }
            .max() ?? 0.0
    }
}
