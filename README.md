# GimnasioApp

App nativa de iOS para registrar entrenamientos de gimnasio, controlar descansos y seguir la progresión de cargas sin depender de planillas ni conexión a internet. Hecha con SwiftUI, SwiftData y Swift Charts (iOS 17+).

## Qué hace

- **Registro rápido durante la sesión**: pesos con teclado decimal (`1.25 kg`, `2.5 kg`), repeticiones con teclado numérico, botón "Listo" para ocultar el teclado y feedback háptico al tildar cada serie completada.
- **Cronómetro de descanso que sobrevive al bloqueo**: calcula el tiempo restante en base a timestamps (`Date`), no a un contador en memoria. Programa una notificación local (`UNUserNotificationCenter`) al finalizar y tiene controles flotantes de `-15s` / `+15s`.
- **Clonado de la última sesión**: al elegir una división muscular podés repetir el último entrenamiento con los pesos y repeticiones precargados como referencia (series destildadas), y cada ejercicio muestra qué hiciste la vez anterior.
- **Historial editable**: podés consultar sesiones anteriores filtradas por división, editar fecha, ejercicios, series o pesos, cargar entrenamientos viejos con fecha personalizada y eliminar sesiones con confirmación.
- **Gráficos de evolución**: curvas en Swift Charts alternando entre volumen total (`kg × reps`) y peso máximo por ejercicio.
- **Offline y recuperación ante cierres**: todo se guarda en SwiftData sobre la marcha; si cerrás la app a mitad de una rutina, el dashboard detecta la sesión abierta y la retoma.

## Capturas

![GimnasioApp Showcase](docs/screenshots/showcase-linkedin.png)

<div align="center">
<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01-dashboard.png" width="220" alt="Dashboard"><br><sub><b>Dashboard</b></sub></td>
    <td align="center"><img src="docs/screenshots/02-entrenamiento-activo.png" width="220" alt="Sesión en vivo y cronómetro"><br><sub><b>Sesión en Vivo + Timer</b></sub></td>
    <td align="center"><img src="docs/screenshots/03-progreso-charts.png" width="220" alt="Gráfico de progresión en Swift Charts"><br><sub><b>Progresión (Swift Charts)</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/04-historial.png" width="220" alt="Historial editable"><br><sub><b>Historial Editable</b></sub></td>
    <td align="center"><img src="docs/screenshots/05-seleccion-division.png" width="220" alt="Selector de división y clonado de rutina"><br><sub><b>Nueva Rutina / Clonar</b></sub></td>
    <td></td>
  </tr>
</table>
</div>

## Estructura del proyecto

```text
ios/GimnasioApp/
├── project.yml                          # Configuración de XcodeGen (iOS 17+)
├── Info.plist                           # Permisos de notificaciones locales
├── App/
│   └── GimnasioApp.swift                # Entry point, ModelContainer y seed inicial
├── Models/
│   ├── Enums.swift                      # DivisionMuscular y GrupoMuscular
│   ├── Ejercicio.swift                  # Catálogo de ejercicios
│   ├── Entrenamiento.swift              # Sesión con borrado en cascada
│   ├── RegistroEjercicio.swift          # Ejercicio dentro de una sesión
│   └── Serie.swift                      # Peso (Decimal), reps y estado
├── Managers/
│   ├── CronometroManager.swift          # Descansos por timestamp y notificaciones locales
│   └── EntrenamientoManager.swift       # Clonado de sesiones previas (deep copy)
├── Helpers/
│   ├── SeedData.swift                   # +35 ejercicios iniciales
│   ├── Formatters.swift                 # Formato de peso, tiempo y volumen
│   └── KeyboardDismiss.swift            # Botón "Listo" para teclados numéricos
└── Views/
    ├── MainTabView.swift
    ├── Components/
    │   └── CronometroFlotanteView.swift
    ├── Dashboard/
    │   ├── DashboardView.swift
    │   └── SeleccionDivisionView.swift
    ├── Entrenamiento/
    │   ├── EntrenamientoActivoView.swift
    │   ├── TarjetaEjercicioView.swift
    │   ├── FilaSerieView.swift
    │   └── SelectorEjerciciosSheet.swift
    ├── Historial/
    │   ├── HistorialView.swift
    │   ├── DetalleEntrenamientoView.swift
    │   └── EditarEntrenamientoSheet.swift
    ├── Estadisticas/
    │   ├── CatalogoEjerciciosView.swift
    │   └── EstadisticasEjercicioView.swift
    └── Ajustes/
        └── ConfiguracionView.swift
```

## Cómo compilar y correr

### En Xcode (con XcodeGen)

```bash
cd ios/GimnasioApp
xcodegen generate
open GimnasioApp.xcodeproj
```

Para instalarla en tu iPhone con cuenta gratuita de Apple:

1. En **Signing & Capabilities**, elegí tu *Personal Team*.
2. Seleccioná tu iPhone y ejecutá con `Cmd + R`.
3. La primera vez, aprobá el perfil en **Ajustes > General > VPN y gestión de dispositivos**.

### Build automático (.IPA)

El workflow `.github/workflows/build-ios.yml` compila el binario Release en `macos-15` con XcodeGen y sube el `.ipa` como artefacto en **Actions**. Cuando se pushea un tag `v*` (por ejemplo `v1.1.0`), también publica automáticamente el Release en GitHub con el `.ipa` adjunto.

## Stack

- Swift 5.9, SwiftUI, SwiftData, Swift Charts, UserNotifications
- XcodeGen, GitHub Actions (`macos-15`)

## Licencia

[MIT](LICENSE)
