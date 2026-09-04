import Foundation
import SwiftData

@Model
final class Serie: Identifiable {
    @Attribute(.unique) var id: UUID
    var numero: Int
    var peso: Decimal
    var repeticiones: Int
    var completada: Bool
    var fechaCompletada: Date?
    var registro: RegistroEjercicio?
    
    init(
        id: UUID = UUID(),
        numero: Int = 1,
        peso: Decimal = 0,
        repeticiones: Int = 0,
        completada: Bool = false,
        fechaCompletada: Date? = nil
    ) {
        self.id = id
        self.numero = numero
        self.peso = peso
        self.repeticiones = repeticiones
        self.completada = completada
        self.fechaCompletada = fechaCompletada
    }
}
