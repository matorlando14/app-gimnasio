import SwiftUI
import SwiftData

struct FilaSerieView: View {
    @Bindable var serie: Serie
    var descansoSegundos: Int
    var alEliminar: (() -> Void)? = nil
    
    @EnvironmentObject var cronometro: CronometroManager
    
    var body: some View {
        HStack(spacing: 12) {
            // Número de Serie
            HStack(spacing: 4) {
                Text("\(serie.numero)")
                    .font(.system(.subheadline, design: .rounded).bold())
                    .foregroundColor(serie.completada ? .secondary : .primary)
            }
            .frame(width: 44, alignment: .leading)
            
            Spacer()
            
            // Input de PESO (Teclado con punto/coma decimal)
            HStack {
                TextField("0", value: $serie.peso, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.center)
                    .font(.system(.body, design: .monospaced).bold())
                    .frame(width: 68, height: 38)
                    .background(Color(UIColor.systemGray6))
                    .cornerRadius(8)
                    .disabled(serie.completada)
            }
            
            // Input de REPETICIONES (Teclado solo números enteros)
            HStack {
                TextField("0", value: $serie.repeticiones, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .font(.system(.body, design: .monospaced).bold())
                    .frame(width: 68, height: 38)
                    .background(Color(UIColor.systemGray6))
                    .cornerRadius(8)
                    .disabled(serie.completada)
            }
            
            // Botón Check (Completar serie)
            Button(action: toggleCompletada) {
                Image(systemName: serie.completada ? "checkmark.square.fill" : "square")
                    .font(.system(size: 24))
                    .foregroundColor(serie.completada ? .green : .gray.opacity(0.5))
                    .frame(width: 44, height: 38)
            }
            .buttonStyle(.borderless)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(serie.completada ? Color.green.opacity(0.12) : Color.clear)
        .contextMenu {
            if let alEliminar = alEliminar {
                Button(role: .destructive, action: alEliminar) {
                    Label("Eliminar serie", systemImage: "trash")
                }
            }
        }
    }
    
    // MARK: - Control de Serie y Disparador de Cronómetro
    private func toggleCompletada() {
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.prepare()
        impact.impactOccurred()
        
        serie.completada.toggle()
        
        if serie.completada {
            serie.fechaCompletada = Date()
            cronometro.iniciar(segundos: descansoSegundos)
        } else {
            serie.fechaCompletada = nil
        }
    }
}
