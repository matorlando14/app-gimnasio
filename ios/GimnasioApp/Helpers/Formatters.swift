import Foundation

struct Formatters {
    static func formatoPeso(_ decimal: Decimal) -> String {
        let nsDecimal = NSDecimalNumber(decimal: decimal)
        let formatter = NumberFormatter()
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        formatter.numberStyle = .decimal
        return (formatter.string(from: nsDecimal) ?? "\(nsDecimal)") + " kg"
    }
    
    static func formatoPesoLimpio(_ decimal: Decimal) -> String {
        let nsDecimal = NSDecimalNumber(decimal: decimal)
        let formatter = NumberFormatter()
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        formatter.numberStyle = .decimal
        return formatter.string(from: nsDecimal) ?? "\(nsDecimal)"
    }
    
    static func formatoTiempoMMSS(segundos: Int) -> String {
        let minutos = max(0, segundos) / 60
        let segs = max(0, segundos) % 60
        return String(format: "%02d:%02d", minutos, segs)
    }
    
    static func formatoFechaRelativa(_ fecha: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(fecha) {
            return "Hoy, " + fecha.formatted(date: .omitted, time: .shortened)
        } else if calendar.isDateInYesterday(fecha) {
            return "Ayer, " + fecha.formatted(date: .omitted, time: .shortened)
        } else {
            return fecha.formatted(date: .abbreviated, time: .shortened)
        }
    }
    
    static func formatoFechaDia(_ fecha: Date) -> String {
        return fecha.formatted(.dateTime.day().month().year())
    }
    
    static func formatoVolumen(_ volumen: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        let formatted = formatter.string(from: NSNumber(value: volumen)) ?? "\(Int(volumen))"
        return "\(formatted) kg"
    }
    
    static func formatoDuracion(minutos: Int) -> String {
        if minutos < 60 {
            return "\(minutos) min"
        } else {
            let horas = minutos / 60
            let restMin = minutos % 60
            return "\(horas) h \(restMin) min"
        }
    }
}
