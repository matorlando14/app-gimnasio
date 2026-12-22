import Foundation
import UserNotifications
import UIKit
import AudioToolbox

@MainActor
final class CronometroManager: ObservableObject {
    @Published var tiempoRestante: Int = 0
    @Published var estaCorriendo: Bool = false
    
    private var fechaFin: Date?
    private var timer: Timer?
    private let notificationID = "gym_descanso_terminado"
    
    init(solicitarPermisos: Bool = true) {
        if solicitarPermisos {
            solicitarPermisosNotificaciones()
        }
    }
    
    // MARK: - Control del Cronómetro
    func iniciar(segundos: Int) {
        // 1. Limpiamos cualquier timer o notificación previa
        detener()
        
        guard segundos > 0 else { return }
        
        // 2. Calculamos la hora exacta de finalización en el futuro
        fechaFin = Date().addingTimeInterval(TimeInterval(segundos))
        tiempoRestante = segundos
        estaCorriendo = true
        
        // 3. Programamos la notificación por si el usuario bloquea el iPhone
        programarNotificacionLocal(segundos: segundos)
        
        // 4. Iniciamos el actualizador visual (UI)
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.actualizarVisual()
            }
        }
    }
    
    func detener() {
        estaCorriendo = false
        tiempoRestante = 0
        fechaFin = nil
        timer?.invalidate()
        timer = nil
        
        // Cancelamos la notificación pendiente si el usuario frenó el timer antes de tiempo
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationID])
    }
    
    func modificarTiempo(segundos: Int) {
        guard estaCorriendo, let actualFechaFin = fechaFin else { return }
        
        // Sumamos o restamos segundos a la fecha de finalización
        let nuevaFechaFin = actualFechaFin.addingTimeInterval(TimeInterval(segundos))
        
        // Si al restar nos pasamos de cero, lo detenemos y sonamos
        if nuevaFechaFin <= Date() {
            dispararAlarma()
        } else {
            fechaFin = nuevaFechaFin
            let tiempoRestanteNuevo = Int(nuevaFechaFin.timeIntervalSince(Date()))
            tiempoRestante = max(0, tiempoRestanteNuevo)
            
            // Reprogramamos la notificación con el nuevo tiempo restante
            programarNotificacionLocal(segundos: tiempoRestante)
        }
    }
    
    // MARK: - Lógica Interna
    private func actualizarVisual() {
        guard let fechaFin = fechaFin else { return }
        let restante = Int(fechaFin.timeIntervalSince(Date()))
        
        if restante <= 0 {
            dispararAlarma()
        } else {
            tiempoRestante = restante
        }
    }
    
    private func dispararAlarma() {
        detener()
        
        // Vibración háptica estilo notificación nativa
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        // Sonido de alerta del sistema
        AudioServicesPlaySystemSound(1005)
    }
    
    // MARK: - Notificaciones
    private func solicitarPermisosNotificaciones() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { concedido, error in
            if let error = error {
                print("Error solicitando permisos de notificación: \(error.localizedDescription)")
            }
        }
    }
    
    private func programarNotificacionLocal(segundos: Int) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationID])
        
        let content = UNMutableNotificationContent()
        content.title = "¡Descanso terminado!"
        content.body = "Preparate para la próxima serie. ¡A darle con todo!"
        content.sound = UNNotificationSound.default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(segundos), repeats: false)
        let request = UNNotificationRequest(identifier: notificationID, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
    
    #if SCREENSHOT_MODE
    func configurarDemo(segundosRestantes: Int) {
        estaCorriendo = true
        tiempoRestante = segundosRestantes
    }
    #endif
}
