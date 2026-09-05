import Foundation
import SwiftData

struct EntrenamientoManager {
    @MainActor
    static func repetirUltimoEntrenamiento(
        de division: DivisionMuscular,
        fecha: Date = Date(),
        context: ModelContext
    ) -> Entrenamiento? {
        // 1. Buscamos el último entrenamiento COMPLETADO de esa división
        let divisionString = division.rawValue
        var descriptor = FetchDescriptor<Entrenamiento>(
            predicate: #Predicate<Entrenamiento> { ent in
                ent.divisionRaw == divisionString && ent.completado == true
            },
            sortBy: [SortDescriptor(\.fechaInicio, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        
        guard let ultimoEntrenamiento = try? context.fetch(descriptor).first else {
            return nil // No hay historial previo de esta división
        }
        
        // 2. Creamos la NUEVA sesión
        let nuevaSesion = Entrenamiento(division: division, fechaInicio: fecha)
        context.insert(nuevaSesion)
        
        // 3. Iteramos ordenadamente sobre los ejercicios de la sesión vieja
        let registrosOrdenados = ultimoEntrenamiento.registros.sorted { $0.orden < $1.orden }
        for registroViejo in registrosOrdenados {
            let nuevoRegistro = RegistroEjercicio(
                orden: registroViejo.orden,
                descansoSegundos: registroViejo.descansoSegundos,
                ejercicio: registroViejo.ejercicio
            )
            context.insert(nuevoRegistro)
            nuevaSesion.registros.append(nuevoRegistro)
            
            // 4. Iteramos sobre las series de ese ejercicio
            let seriesOrdenadas = registroViejo.series.sorted { $0.numero < $1.numero }
            for serieVieja in seriesOrdenadas {
                // Copiamos el peso y las repeticiones como PLANTILLA,
                // pero la nueva serie arranca con completada = false
                let nuevaSerie = Serie(
                    numero: serieVieja.numero,
                    peso: serieVieja.peso,
                    repeticiones: serieVieja.repeticiones,
                    completada: false,
                    fechaCompletada: nil
                )
                context.insert(nuevaSerie)
                nuevoRegistro.series.append(nuevaSerie)
            }
        }
        
        try? context.save()
        return nuevaSesion
    }
}
