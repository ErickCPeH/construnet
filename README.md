# ConstruNet (Flutter: Android + iOS)

Proyecto multiplataforma en Flutter (Dart) para la aplicacion corporativa **ConstruNet**, incluyendo las carpetas `/android` e `/ios` configuradas y la capa de servicios preparada para conectar futuros microservicios REST.

## Como ejecutar el proyecto

1. Descomprime el ZIP en una carpeta llamada `construnet`.
2. Instala las dependencias de Dart/Flutter:
   ```bash
   flutter pub get
   ```
3. Para generar o sincronizar los archivos locales dependientes de tu entorno (como `android/local.properties`, `gradlew` y `ios/Flutter/Generated.xcconfig`), ejecuta una vez:
   ```bash
   flutter create --platforms=android,ios .
   ```
   *(Flutter respeta tu codigo existente en `lib/`, `android/` e `ios/` y solo agrega los archivos locales faltantes).*
4. **En macOS (para iOS):** instala los pods si agregas plugins nativos:
   ```bash
   cd ios && pod install && cd ..
   ```
5. Ejecuta la aplicacion en un emulador Android, simulador iOS o dispositivo fisico:
   ```bash
   flutter run
   ```

## Estructura incluida

- `lib/`: Pantallas, modelos y servicios simulados de ConstruNet.
- `android/`: Configuracion Gradle, manifiestos, `MainActivity.kt`, estilos e iconos `mipmap-*`.
- `ios/`: Configuracion Xcode (`Runner.xcodeproj`, `Runner.xcworkspace`), `Podfile`, `AppDelegate.swift`, `Info.plist` (con nombre `ConstruNet` y permisos de camara/galeria preparados), storyboards e iconos `Assets.xcassets`.
- `pubspec.yaml` y `analysis_options.yaml`: Dependencias y reglas de analisis estatico.
