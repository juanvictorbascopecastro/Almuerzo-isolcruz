# isolcruz

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Guía de Compilación y Ejecución (iOS y Android)

### Android

- **Generar APK en modo release (para pruebas locales o distribución directa):**

  ```sh
  flutter build apk --release
  ```

- **Generar AppBundle para Play Store (`.aab` recomendado por Google):**
  ```sh
  flutter build appbundle --release
  ```

### iOS

Si deseas ejecutar tu aplicación Flutter en iOS y generar todos los archivos necesarios, puedes seguir estos comandos:

1. **Limpiar el proyecto:**

   ```sh
   flutter clean
   flutter clean && flutter pub get && cd ios && pod repo update && pod install && cd ..
   ```

2. **Descargar dependencias:**

   ```sh
   flutter pub get
   ```

3. **Actualizar dependencias de iOS (CocoaPods):**

   ```sh
   cd ios
   pod install --repo-update
   cd ..
   ```

   _Si tienes problemas con Pods:_

   ```sh
   cd ios
   rm -rf Pods Podfile.lock
   pod install --repo-update
   cd ..
   ```

4. **Verificar dispositivos disponibles:**

   ```sh
   flutter devices
   ```

5. **Ejecutar en simulador iOS:**

   ```sh
   flutter run
   ```

   _O especificando un dispositivo:_

   ```sh
   flutter run -d "iPhone 16"
   ```

6. **Abrir el proyecto en Xcode:**

   ```sh
   open ios/Runner.xcworkspace
   ```

## Comandos Útiles

- **Renombrar el paquete de la aplicación (Android/iOS):**

  ```bash
  dart run change_app_package_name:main com.isolcruz.almuerzo
  ```

- **Generar el ícono de la aplicación (launcher icon):**

  ```bash
  dart run flutter_launcher_icons
  ```

- **Generar la pantalla de carga nativa (splash screen):**

dart run flutter_native_splash:create

## Desplegar funciones de Firebase

```bash
firebase deploy --only functions
```
