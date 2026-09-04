# 🏋️‍♂️ GimnasioApp (iOS 17+ / SwiftUI / SwiftData / Swift Charts)

Aplicación nativa de gimnasio y registro de entrenamientos diseñada bajo los principios de **Fricción Cero en el Gimnasio**, **Automatización con Deep Copy** ("Chau planillas de Excel"), **Persistencia Atómica con SwiftData** y **Cronómetro Resiliente a Bloqueos**.

---

## 🏛️ Arquitectura del Proyecto

```plaintext
ios/GimnasioApp/
├── project.yml                          # Configuración de XcodeGen para target iOS 17
├── Info.plist                           # Permisos de notificaciones locales y configuración
├── App/
│   └── GimnasioApp.swift                # Entry point, ModelContainer y auto-seed de catálogo
├── Models/
│   ├── Enums.swift                      # DivisionMuscular y GrupoMuscular
│   ├── Ejercicio.swift                  # Catálogo desacoplado de ejercicios
│   ├── Entrenamiento.swift              # Sesión de entrenamiento con borrado en cascada
│   ├── RegistroEjercicio.swift          # Relación ejercicio en sesión y series
│   └── Serie.swift                      # Serie con peso Decimal, reps y completada
├── Managers/
│   ├── CronometroManager.swift          # Temporizador resiliente con Timestamps y UserNotifications
│   └── EntrenamientoManager.swift       # Motor de Deep Copy para clonar sesiones previas
├── Helpers/
│   ├── SeedData.swift                   # +35 ejercicios clásicos precargados
│   ├── Formatters.swift                 # Utilidades de formato para peso, tiempo y volumen
│   └── KeyboardDismiss.swift            # Botón "Listo" para teclados numéricos
└── Views/
    ├── MainTabView.swift                # TabView principal (4 pestañas)
    ├── Components/
    │   └── CronometroFlotanteView.swift # Barra flotante animada con -15s / +15s y cancelación
    ├── Dashboard/
    │   ├── DashboardView.swift          # Crash Recovery instantáneo, hero button y métricas
    │   └── SeleccionDivisionView.swift  # Selector de rutina o repetición de la última sesión
    ├── Entrenamiento/
    │   ├── EntrenamientoActivoView.swift# Pantalla viva de entrenamiento y estadísticas
    │   ├── TarjetaEjercicioView.swift   # Tarjeta con historial rápido de sobrecarga progresiva
    │   ├── FilaSerieView.swift          # Fila interactiva con teclados numéricos directos y haptics
    │   └── SelectorEjerciciosSheet.swift# Modal para buscar y agregar ejercicios del catálogo
    ├── Historial/
    │   ├── HistorialView.swift          # Lista cronológica con filtros por división muscular
    │   └── DetalleEntrenamientoView.swift# Detalle completo y botón de repetición
    ├── Estadisticas/
    │   ├── CatalogoEjerciciosView.swift # Explorador de ejercicios para ver curvas de progresión
    │   └── EstadisticasEjercicioView.swift # Gráficos Swift Charts (Volumen vs Peso Máximo)
    └── Ajustes/
        └── ConfiguracionView.swift      # Ajustes de descansos, notificaciones y base de datos
```

---

## ✨ Características Principales

1. **⚡ Fricción Cero en Sesión Activa**:
   - Campos de peso con formato decimal (`.decimalPad`) para tolerar pesos fraccionados como `1.25 kg` o `2.5 kg`.
   - Campos de repeticiones con `.numberPad`.
   - Barra de herramientas con botón **"Listo"** y `.scrollDismissesKeyboard(.immediately)` para que el teclado nunca obstruya las tarjetas.
   - Botón de checkmark con respuesta háptica física (`UIImpactFeedbackGenerator`), bloqueo de edición accidental y cambio visual de estado.

2. **⏱️ Cronómetro Inteligente en Background**:
   - No depende de un temporizador en memoria que se congele al bloquear la pantalla o cambiar a WhatsApp.
   - Basado en **Timestamps** (`Date().addingTimeInterval(...)`), sincronizando el tiempo exacto al volver a encender la pantalla.
   - Notificaciones push locales nativas (`UNUserNotificationCenter`) y alerta sonora con vibración al terminar el descanso.
   - Barra flotante accesible en toda la vista de entrenamiento con botones de ajuste rápido (`-15s` y `+15s`).

3. **📋 Deep Copy Inteligente ("Chau Excel")**:
   - Tocá **"Repetir último entrenamiento"** en cualquier división (ej. Pecho y Tríceps) y la app clonará exactamente la sesión anterior con los pesos y repeticiones listos como plantilla, pero con las series destildadas para arrancar hoy.
   - En cada ejercicio, la tarjeta muestra el historial rápido: *"Última vez: 60 kg × 10, 60 kg × 9"*, facilitando aplicar **Sobrecarga Progresiva**.

4. **📈 Swift Charts con Suavizado Catmull-Rom**:
   - Visualizá tu evolución por ejercicio a lo largo del tiempo.
   - Alterná con un solo toque entre **Volumen Total (kg × reps)** y **Peso Máximo**.
   - Curvas suaves premium estilo Apple Fitness con sombreado de área degradada.
   - Procesamiento ultrarrápido en memoria sin ralentizar la interfaz.

5. **🛡️ Crash Recovery y 100% Offline**:
   - Persistencia atómica mediante SwiftData: no hay botón "Guardar"; si la app se cierra o el celular se queda sin batería, el `DashboardView` detecta la sesión abierta y la restaura exactamente donde la dejaste.
   - Funciona sin conexión a internet.

---

## 🚀 Cómo abrir y correr la app en Xcode

### Opción A: Usando XcodeGen (Recomendado)
1. En tu terminal (macOS), navegá a la carpeta:
   ```bash
   cd ios/GimnasioApp
   ```
2. Ejecutá:
   ```bash
   xcodegen generate
   ```
3. Abrí el archivo generado `GimnasioApp.xcodeproj` en Xcode.

### Opción B: Creando el proyecto en Xcode
1. Abrí **Xcode** en tu Mac.
2. Seleccioná **"Create New Project"** -> **iOS App** -> Nombre: `GimnasioApp` (elegí SwiftUI y SwiftData).
3. Arrastrá las carpetas `App`, `Models`, `Managers`, `Helpers` y `Views` dentro de tu proyecto en Xcode.

---

## 📱 Cómo instalar y correr en tu iPhone físico (Gratis)

1. Conectá tu iPhone por cable o asegurate de estar en la misma red Wi-Fi.
2. En Xcode, seleccioná el target **GimnasioApp** -> pestaña **"Signing & Capabilities"**.
3. En **"Team"**, seleccioná tu **Apple ID gratuito** (*Personal Team*). Xcode generará automáticamente el perfil de aprovisionamiento.
4. Seleccioná tu iPhone en la barra superior de dispositivos y dale a **Run (Cmd + R)**.
5. En tu iPhone, si es la primera vez que instalás una app propia:
   - Andá a **Ajustes > General > VPN y gestión de dispositivos**.
   - Tocá tu Apple ID y presioná **"Confiar en la app"**.

---

## 🤖 Compilación Automática en la Nube (.IPA con GitHub Actions)

El repositorio incluye un workflow en `.github/workflows/build-ios.yml` configurado para ejecutarse en cada `push` a la rama `main`:
1. Ejecuta una máquina virtual `macos-15`.
2. Instala **XcodeGen** y genera el `.xcodeproj`.
3. Compila el binario Release con `xcodebuild` para `iphoneos`.
4. Empaqueta el archivo `.IPA` y lo sube como artefacto descargable en la pestaña **Actions** de GitHub listo para instalar.
