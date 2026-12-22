import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \Entrenamiento.fechaInicio, order: .reverse)
    private var entrenamientos: [Entrenamiento]
    
    @State private var mostrarSeleccionDivision = false
    @State private var sesionParaAbrir: Entrenamiento? = nil
    
    // MARK: - Crash Recovery & Detección Atómica
    private var sesionEnCurso: Entrenamiento? {
        entrenamientos.first(where: { !$0.completado })
    }
    
    // Entrenamientos completados
    private var entrenamientosCompletados: [Entrenamiento] {
        entrenamientos.filter { $0.completado }
    }
    
    // Estadísticas de los últimos 7 días
    private var entrenamientosEstaSemana: [Entrenamiento] {
        let unaSemanaAtras = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return entrenamientosCompletados.filter { $0.fechaInicio >= unaSemanaAtras }
    }
    
    private var volumenSemana: Double {
        entrenamientosEstaSemana.reduce(0.0) { $0 + $1.volumenTotal }
    }
    
    private var minutosSemana: Int {
        entrenamientosEstaSemana.reduce(0) { $0 + $1.duracionMinutos }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Tarjeta de Sesión Activa (Crash Recovery Inmediato)
                    if let activa = sesionEnCurso {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                HStack(spacing: 6) {
                                    Circle()
                                        .fill(Color.red)
                                        .frame(width: 8, height: 8)
                                    Text("EN CURSO")
                                        .font(.caption.bold())
                                        .foregroundColor(.red)
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.red.opacity(0.12))
                                .clipShape(Capsule())
                                
                                Spacer()
                                
                                Text(Formatters.formatoFechaRelativa(activa.fechaInicio))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(activa.division.rawValue)
                                    .font(.title2.bold())
                                    .foregroundColor(.primary)
                                
                                Text("\(activa.registros.count) ejercicios • \(activa.seriesCompletadasCount)/\(activa.totalSeriesCount) series hechas")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Button(action: {
                                sesionParaAbrir = activa
                            }) {
                                HStack {
                                    Image(systemName: "play.fill")
                                    Text("Continuar Entrenamiento")
                                        .fontWeight(.bold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                        }
                        .padding(18)
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(Color.blue.opacity(0.3), lineWidth: 1.5)
                        )
                        .shadow(color: Color.blue.opacity(0.08), radius: 10, y: 4)
                        .padding(.horizontal, 16)
                    } else {
                        // MARK: - Hero Card: Iniciar Entrenamiento Nuevo
                        Button(action: {
                            mostrarSeleccionDivision = true
                        }) {
                            HStack(spacing: 16) {
                                Image(systemName: "figure.strengthtraining.traditional")
                                    .font(.system(size: 34))
                                    .foregroundColor(.white)
                                    .padding(14)
                                    .background(Color.white.opacity(0.2))
                                    .clipShape(Circle())
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Comenzar Rutina")
                                        .font(.title3.bold())
                                        .foregroundColor(.white)
                                    Text("Elegir grupo o repetir el último")
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.85))
                                }
                                
                                Spacer()
                                
                                Image(systemName: "arrow.right.circle.fill")
                                    .font(.title)
                                    .foregroundColor(.white)
                            }
                            .padding(20)
                            .background(
                                LinearGradient(
                                    colors: [Color.blue, Color.indigo],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .shadow(color: Color.blue.opacity(0.3), radius: 10, y: 5)
                        }
                        .padding(.horizontal, 16)
                    }
                    
                    // MARK: - Resumen Semanal
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Actividad de los últimos 7 días")
                            .font(.headline)
                            .foregroundColor(.primary)
                            .padding(.horizontal, 16)
                        
                        HStack(spacing: 12) {
                            // Sesiones
                            MetricBoxView(
                                titulo: "Sesiones",
                                valor: "\(entrenamientosEstaSemana.count)",
                                icono: "flame.fill",
                                color: .orange
                            )
                            
                            // Volumen
                            MetricBoxView(
                                titulo: "Volumen",
                                valor: Formatters.formatoVolumen(volumenSemana),
                                icono: "scalemass.fill",
                                color: .blue
                            )
                            
                            // Tiempo
                            MetricBoxView(
                                titulo: "Tiempo",
                                valor: Formatters.formatoDuracion(minutos: minutosSemana),
                                icono: "clock.fill",
                                color: .green
                            )
                        }
                        .padding(.horizontal, 16)
                    }
                    
                    // MARK: - Entrenamientos Recientes
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Últimas Sesiones")
                                .font(.headline)
                                .foregroundColor(.primary)
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                        
                        if entrenamientosCompletados.isEmpty {
                            ContentUnavailableView(
                                "Sin entrenamientos todavía",
                                systemImage: "figure.strengthtraining.traditional",
                                description: Text("Comenzá tu primera rutina para ver tu progreso reflejado aquí.")
                            )
                            .padding(.vertical, 20)
                        } else {
                            VStack(spacing: 10) {
                                ForEach(entrenamientosCompletados.prefix(4)) { ent in
                                    HStack(spacing: 14) {
                                        Image(systemName: ent.division.icono)
                                            .font(.title3)
                                            .foregroundColor(.blue)
                                            .frame(width: 42, height: 42)
                                            .background(Color.blue.opacity(0.1))
                                            .clipShape(Circle())
                                        
                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(ent.division.rawValue)
                                                .font(.body.bold())
                                                .foregroundColor(.primary)
                                            
                                            HStack(spacing: 8) {
                                                Text(Formatters.formatoFechaRelativa(ent.fechaInicio))
                                                Text("•")
                                                Text(Formatters.formatoDuracion(minutos: ent.duracionMinutos))
                                            }
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                        }
                                        
                                        Spacer()
                                        
                                        VStack(alignment: .trailing, spacing: 3) {
                                            Text(Formatters.formatoVolumen(ent.volumenTotal))
                                                .font(.subheadline.bold())
                                                .foregroundColor(.primary)
                                            Text("\(ent.seriesCompletadasCount) series")
                                                .font(.caption2)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    .padding(14)
                                    .background(Color(UIColor.secondarySystemGroupedBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                }
                .padding(.vertical, 14)
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle("Gym Tracker")
            .sheet(isPresented: $mostrarSeleccionDivision) {
                SeleccionDivisionView { nuevaSesion in
                    sesionParaAbrir = nuevaSesion
                }
            }
            .fullScreenCover(item: $sesionParaAbrir) { ent in
                NavigationStack {
                    EntrenamientoActivoView(entrenamiento: ent)
                }
            }
        }
    }
}

// MARK: - Mini Caja de Métrica
private struct MetricBoxView: View {
    let titulo: String
    let valor: String
    let icono: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icono)
                    .foregroundColor(color)
                    .font(.caption)
                Spacer()
            }
            
            Text(valor)
                .font(.system(.subheadline, design: .rounded).bold())
                .foregroundColor(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            
            Text(titulo)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
