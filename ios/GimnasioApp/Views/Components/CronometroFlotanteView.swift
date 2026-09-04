import SwiftUI

struct CronometroFlotanteView: View {
    @EnvironmentObject var cronometro: CronometroManager
    
    var body: some View {
        VStack {
            if cronometro.estaCorriendo {
                HStack(spacing: 16) {
                    // Botón Restar 15s
                    Button(action: {
                        cronometro.modificarTiempo(segundos: -15)
                    }) {
                        Text("-15s")
                            .font(.system(.subheadline, design: .rounded).bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.2))
                            .clipShape(Capsule())
                    }
                    
                    // Tiempo Formateado MM:SS
                    Text(Formatters.formatoTiempoMMSS(segundos: cronometro.tiempoRestante))
                        .font(.system(size: 28, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                        .frame(minWidth: 90)
                    
                    // Botón Sumar 15s
                    Button(action: {
                        cronometro.modificarTiempo(segundos: 15)
                    }) {
                        Text("+15s")
                            .font(.system(.subheadline, design: .rounded).bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.2))
                            .clipShape(Capsule())
                    }
                    
                    Spacer()
                    
                    // Botón Cancelar (X)
                    Button(action: {
                        cronometro.detener()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.85))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    LinearGradient(
                        colors: [Color.blue, Color.blue.opacity(0.85)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: Color.blue.opacity(0.4), radius: 12, x: 0, y: 6)
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: cronometro.estaCorriendo)
    }
}
