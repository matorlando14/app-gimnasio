import SwiftUI
import SwiftData
import Charts

// MARK: - Estructura Auxiliar para el Gráfico
struct DatoProgresion: Identifiable {
    let id = UUID()
    let fecha: Date
    let volumenTotal: Double // Swift Charts usa Double
    let pesoMaximo: Double
    let seriesCount: Int
}

enum MetricaGrafico: String, CaseIterable {
    case volumen = "Volumen Total"
    case pesoMaximo = "Peso Máximo"
}

struct EstadisticasEjercicioView: View {
    var ejercicio: Ejercicio
    
    // Traemos todo el historial para filtrarlo en memoria (más rápido y seguro en SwiftData)
    @Query private var todosLosRegistros: [RegistroEjercicio]
    
    @State private var datosGrafico: [DatoProgresion] = []
    @State private var metricaSeleccionada: MetricaGrafico = .volumen
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // MARK: - Selector de Métrica
                Picker("Métrica", selection: $metricaSeleccionada) {
                    ForEach(MetricaGrafico.allCases, id: \.self) { metrica in
                        Text(metrica.rawValue).tag(metrica)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.top, 8)
                
                // MARK: - Gráfico de Progresión
                if datosGrafico.isEmpty {
                    ContentUnavailableView(
                        "Sin datos suficientes",
                        systemImage: "chart.xyaxis.line",
                        description: Text("Completá este ejercicio en al menos una sesión para ver tu curva de progreso.")
                    )
                    .frame(height: 280)
                } else {
                    VStack(alignment: .leading, spacing: 10) {
                        Chart(datosGrafico) { dato in
                            // Dibujamos la línea de tendencia suave (Catmull-Rom)
                            LineMark(
                                x: .value("Fecha", dato.fecha),
                                y: .value("Valor", valorParaGrafico(dato))
                            )
                            .interpolationMethod(.catmullRom)
                            .foregroundStyle(Color.blue)
                            .lineStyle(StrokeStyle(lineWidth: 3))
                            
                            // Agregamos los puntos exactos sobre la línea
                            PointMark(
                                x: .value("Fecha", dato.fecha),
                                y: .value("Valor", valorParaGrafico(dato))
                            )
                            .foregroundStyle(Color.blue)
                            .annotation(position: .top) {
                                Text(formatearValor(valorParaGrafico(dato)))
                                    .font(.caption2).bold()
                                    .foregroundColor(.secondary)
                            }
                            
                            // Sombreado debajo de la línea para un look moderno
                            AreaMark(
                                x: .value("Fecha", dato.fecha),
                                y: .value("Valor", valorParaGrafico(dato))
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.blue.opacity(0.3), .clear],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        }
                        .chartXAxis {
                            AxisMarks(values: .automatic(desiredCount: 5)) { value in
                                if let date = value.as(Date.self) {
                                    AxisValueLabel {
                                        Text(date.formatted(.dateTime.day().month()))
                                    }
                                }
                                AxisGridLine()
                            }
                        }
                        .frame(height: 280)
                        .padding()
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .padding(.horizontal)
                    }
                    
                    // MARK: - Historial Detallado por Sesión
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Registro Histórico")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        VStack(spacing: 8) {
                            ForEach(datosGrafico.reversed()) { dato in
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(Formatters.formatoFechaDia(dato.fecha))
                                            .font(.subheadline.bold())
                                        Text("\(dato.seriesCount) series completadas")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    VStack(alignment: .trailing, spacing: 4) {
                                        Text("Tope: \(String(format: "%.1f kg", dato.pesoMaximo))")
                                            .font(.subheadline.bold())
                                            .foregroundColor(.blue)
                                        Text("Volumen: \(Formatters.formatoVolumen(dato.volumenTotal))")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .padding(12)
                                .background(Color(UIColor.secondarySystemGroupedBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .padding(.vertical)
        }
        .background(Color(UIColor.systemGroupedBackground))
        .navigationTitle(ejercicio.nombre)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: calcularProgresion)
        .onChange(of: todosLosRegistros.count) { _, _ in
            calcularProgresion()
        }
    }
    
    // MARK: - Lógica de Cálculo y Matemática
    private func calcularProgresion() {
        // 1. Filtramos solo los registros de ESTE ejercicio en sesiones COMPLETADAS
        let historialDelEjercicio = todosLosRegistros.filter { registro in
            registro.ejercicio?.id == ejercicio.id &&
            registro.entrenamiento?.completado == true
        }
        
        // 2. Ordenamos cronológicamente (del más viejo al más nuevo para el gráfico de izq a der)
        let registrosOrdenados = historialDelEjercicio.sorted {
            ($0.entrenamiento?.fechaInicio ?? Date.distantPast) <
            ($1.entrenamiento?.fechaInicio ?? Date.distantPast)
        }
        
        // 3. Calculamos la matemática determinista por cada sesión
        var nuevosDatos: [DatoProgresion] = []
        for registro in registrosOrdenados {
            guard let fecha = registro.entrenamiento?.fechaInicio else { continue }
            
            var volumenSesion: Double = 0
            var pesoMaximoSesion: Double = 0
            var seriesCompletadasCount = 0
            
            // Solo contamos las series que fueron marcadas como completadas (tildadas)
            for serie in registro.series where serie.completada {
                let pesoDouble = NSDecimalNumber(decimal: serie.peso).doubleValue
                let repsDouble = Double(serie.repeticiones)
                
                volumenSesion += (pesoDouble * repsDouble)
                if pesoDouble > pesoMaximoSesion {
                    pesoMaximoSesion = pesoDouble
                }
                seriesCompletadasCount += 1
            }
            
            if seriesCompletadasCount > 0 {
                nuevosDatos.append(DatoProgresion(
                    fecha: fecha,
                    volumenTotal: volumenSesion,
                    pesoMaximo: pesoMaximoSesion,
                    seriesCount: seriesCompletadasCount
                ))
            }
        }
        
        datosGrafico = nuevosDatos
    }
    
    private func valorParaGrafico(_ dato: DatoProgresion) -> Double {
        switch metricaSeleccionada {
        case .volumen: return dato.volumenTotal
        case .pesoMaximo: return dato.pesoMaximo
        }
    }
    
    private func formatearValor(_ valor: Double) -> String {
        return String(format: "%.0f kg", valor)
    }
}
