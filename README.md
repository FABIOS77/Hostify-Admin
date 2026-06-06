# Hostify Admin 🚀

Esta es la aplicación de administración para la plataforma **Hostify**, diseñada específicamente para los vendedores y administradores de hospedajes. Proyecto desarrollado con **Flutter** para ofrecer una experiencia móvil multiplataforma fluida y eficiente.

---

## 🛠️ Requisitos Previos

Antes de comenzar, asegúrate de tener instalado lo siguiente en tu entorno de desarrollo:

*   [Flutter SDK](https://docs.flutter.dev/get-started/install) (Versión recomendada: compatible con el SDK de Dart `^3.9.2` o superior)
*   [Dart SDK](https://dart.dev/get-started)
*   Un emulador o dispositivo físico configurado (Android/iOS) con modo desarrollador activo.
*   Editor de código recomendado: **VS Code** o **Android Studio** con las extensiones de Flutter y Dart instaladas.

---

## 📦 Características y Dependencias Clave

El proyecto hace uso de las siguientes librerías de Flutter:
*   `provider`: Para la gestión de estado de la aplicación.
*   `http`: Para el consumo de APIs REST.
*   `shared_preferences`: Para persistencia local de datos básicos (sesión del usuario, configuración, etc.).
*   `google_maps_flutter`: Para la integración de mapas de Google (selección y visualización de ubicaciones).
*   `image_picker`: Para seleccionar fotos e imágenes desde la galería o la cámara.

---

## 🚀 Instalación y Ejecución

Sigue estos pasos para clonar y ejecutar el proyecto localmente:

### 1. Clonar el repositorio
```bash
git clone https://github.com/FABIOS77/Hostify-Admin.git
cd Hostify-Admin
```

### 2. Descargar las dependencias
Obtén todos los paquetes de Pub definidos en el archivo `pubspec.yaml`:
```bash
flutter pub get
```

### 3. Configuración de API Key para Google Maps (Importante)
Para que los mapas funcionen correctamente, debes proveer tu propia API Key de Google Maps:

#### 🤖 Android:
Edita el archivo [AndroidManifest.xml](file:///android/app/src/main/AndroidManifest.xml) y añade la API Key dentro de la etiqueta `<application>`:
```xml
<meta-data android:name="com.google.android.geo.API_KEY"
           android:value="TU_API_KEY_AQUÍ"/>
```

#### 🍏 iOS:
Edita el archivo `AppDelegate.swift` (o `AppDelegate.m`) y añade tu API Key:
```swift
import UIKit
import Flutter
import GoogleMaps // Importar GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("TU_API_KEY_AQUÍ") // Configurar API Key
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

### 4. Ejecutar el proyecto
Asegúrate de tener un emulador abierto o un dispositivo conectado y ejecuta:
```bash
flutter run
```

O si prefieres ejecutarlo en un dispositivo o emulador específico:
```bash
flutter devices # Listar dispositivos disponibles
flutter run -d <id_del_dispositivo>
```

---

## 🏗️ Estructura del Proyecto

*   `lib/`: Contiene el código fuente de Dart principal.
    *   `main.dart`: Punto de entrada de la aplicación.
*   `assets/`: Carpeta para recursos estáticos como imágenes y fuentes.
*   `android/` & `ios/`: Configuraciones nativas de la plataforma correspondiente.
