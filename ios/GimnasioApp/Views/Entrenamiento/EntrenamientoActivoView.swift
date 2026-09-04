import SwiftUI
import SwiftData

struct EntrenamientoActivoView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Bindable var entrenamiento: Entrenamiento
    
    @State private var mostrarSelectorEjercicios = false
    @State private var mostrarConfirmacionFinalizar = false
    @State private var mostrarConfirmacionDescartar = false
    
    // Timer para actualizar en tiempo real el tiempo transcurrido
    @State private var tiempoActual = Date()
    let timerRefresco = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()
    
    private var minutosTranscurridos: Int {
        let diff = tiempoActual.timeIntervalSince(entrenamiento.fechaInicio)
        return max(1, Int(diff / 60))
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Barra Resumen de Sesión en Vivo
                    HStack(spacing: 16) {
                        HStack(spacing: 6) {
                            Image(systemName: "stopwatch.fill")
                                .foregroundColor(.blue)
                            Text(Formatters.formatoDuracion(minutos: minutosTranscurridos))
                                .fontWeight(.semibold)
                        }
                        
                        Divider().frame(height: 16)
                        
                        HStack(spacing: 6) {
                            Image(systemName: "scalemass.fill")
                                .foregroundColor(.orange)
                            Text(Formatters.formatoVolumen(entrenamiento.volumenTotal))
                                .fontWeight(.semibold)
                        }
                        
                        Divider().frame(height: 16)
                        
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("\(entrenamiento.seriesCompletadasCount)/\(entrenamiento.totalSeriesCount)")
                                .fontWeight(.semibold)
                        }
                    }
                    .font(.caption)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color(UIColor.secondarySystemGroupedBackground))
                    .clipShape(Capsule())
                    .shadow(color: Color.black.opacity(0.03), radius: 4, y: 2)
                    .padding(.top, 8)
                    
                    // MARK: - Lista de Tarjetas de Ejercicios
                    if entrenamiento.registros.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "dumbbell.fill")
                                .font(.system(size: 48))
                                .foregroundColor(.gray.opacity(0.4))
                                .padding(.top, 40)
                            
                            Text("No hay ejercicios en esta sesión")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            Text("Tocá el botón abajo para agregar el primer ejercicio de tu rutina.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                        }
                    } else {
                        let registrosOrdenados = entrenamiento.registros.sorted(by: { $0.orden < $1.orden })
                        ForEach(registrosOrdenados) { registro in
                            TarjetaEjercicioView(registro: registro)
                        }
                    }
                    
                    // MARK: - Botón para agregar ejercicio
                    Button(action: { mostrarSelectorEjercicios = true }) {
                        HStack {
                            Image(systemName: "plus")
                            Text("Agregar Ejercicio")
                        }
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue.opacity(0.12))
                        .foregroundColor(.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .padding(.horizontal, 16)
                    
                    // Espacio inferior para evitar que el cronómetro flotante tape la última tarjeta
                    Spacer().frame(height: 90)
                }
                .padding(.vertical, 8)
            }
            .scrollDismissesKeyboard(.immediately)
            .conBotonListoTeclado()
            
            // MARK: - Cronómetro Flotante Superpuesto
            CronometroFlotanteView()
        }
        .navigationTitle(entrenamiento.division.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Menu {
                    Button("Guardar y continuar luego") {
                        // Al estar con SwiftData se persiste atómicamente, solo salimos
                        dismiss()
                    }
                    
                    Divider()
                    
                    Button(role: .destructive) {
                        mostrarConfirmacionDescartar = true
                    } label: {
                        Label("Descartar entrenamiento", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .fontWeight(.semibold)
                }
            }
            
            ToolbarItem(placement: .confirmationAction) {
                Button("Finalizar") {
                    mostrarConfirmacionFinalizar = true
                }
                .bold()
                .foregroundColor(.green)
            }
        }
        .onReceive(timerRefresco) { date in
            tiempoActual = date
        }
        .sheet(isPresented: $mostrarSelectorEjercicios) {
            SelectorEjerciciosSheet(entrenamiento: entrenamiento)
        }
        .confirmationDialog(
            "¿Finalizar entrenamiento?",
            isPresented: $mostrarConfirmacionFinalizar,
            titleVisibility: .visible
        ) {
            Button("Finalizar y Guardar") {
                finalizarEntrenamiento()
            }
            Button("Continuar entrenando", role: .cancel) {}
        } message: {
            Text("Se guardarán todas las series completadas y se registrará tu volumen total.")
        }
        .confirmationDialog(
            "¿Descartar sesión?",
            isPresented: $mostrarConfirmacionDescartar,
            titleVisibility: .visible
        ) {
            Button("Descartar y borrar", role: .destructive) {
                modelContext.delete(entrenamiento)
                try? modelContext.save()
                dismiss()
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Se perderán todos los datos cargados en esta sesión.")
        }
    }
    
    // MARK: - Finalización de Sesión
    private func finalizarEntrenamiento() {
        entrenamiento.completado = true
        entrenamiento.fechaFin = Date()
        try? modelContext.save()
        dismiss()
    }
}
