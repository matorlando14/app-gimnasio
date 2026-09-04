import Foundation
import SwiftData

@Model
final class Ejercicio: Identifiable {
    @Attribute(.unique) var id: UUID
    var nombre: String
    var grupoMuscularRaw: String
    var descansoSugeridoSegundos: Int
    var esPersonalizado: Bool
    var notas: String
    
    var grupoMuscular: GrupoMuscular {
        get {
            GrupoMuscular(rawValue: grupoMuscularRaw) ?? .cuerpoCompleto
        }
        set {
            grupoMuscularRaw = newValue.rawValue
        }
    }
    
    init(
        id: UUID = UUID(),
        nombre: String,
        grupoMuscular: GrupoMuscular,
        descansoSugeridoSegundos: Int = 90,
        esPersonalizado: Bool = false,
        notas: String = ""
    ) {
        self.id = id
        self.nombre = nombre
        self.grupoMuscularRaw = grupoMuscular.rawValue
        self.descansoSugeridoSegundos = descansoSugeridoSegundos
        self.esPersonalizado = esPersonalizado
        self.notas = notas
    }
}
