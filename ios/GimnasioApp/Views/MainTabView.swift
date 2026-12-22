import SwiftUI

struct MainTabView: View {
    @State private var seleccionTab: Int
    
    init(tabInicial: Int = 0) {
        _seleccionTab = State(initialValue: tabInicial)
    }
    
    var body: some View {
        TabView(selection: $seleccionTab) {
            DashboardView()
                .tabItem {
                    Label("Entrenar", systemImage: "figure.strengthtraining.traditional")
                }
                .tag(0)
            
            HistorialView()
                .tabItem {
                    Label("Historial", systemImage: "calendar.badge.clock")
                }
                .tag(1)
            
            CatalogoEjerciciosView()
                .tabItem {
                    Label("Ejercicios", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(2)
            
            ConfiguracionView()
                .tabItem {
                    Label("Ajustes", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
    }
}
