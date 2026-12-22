CARTIER — RECURSOS AÑADIDOS AL PROYECTO ORIGINAL

Este archivo conserva el ZIP original sin modificar su código Swift, servicios,
autenticación, licencias, configuración ni payloads .3105.

Recursos añadidos:
- ThreeOneOSFive/CartierResources/CartierWallpaper.jpeg
- ThreeOneOSFive/CartierResources/CartierAppIconSource.jpeg
- ThreeOneOSFive/CartierResources/CartierAudio.mp3

IMPORTANTE:
Estos recursos están incluidos como archivos fuente, pero no están conectados
a la interfaz ni al bundle de la app. No se afirma que el reproductor, el icono,
el fondo, los nombres de patches o los switches estén implementados.
Este ZIP no es una versión final de CARTIER ni una IPA verificada.

Para integrar el audio, el fondo y el icono correctamente hay que editar el
target de Xcode/XcodeGen y los componentes SwiftUI correspondientes. El ZIP
original no incluye un proyecto Xcode ni project.yml, así que no se debe
inventar una configuración de compilación.

Cambios de interfaz de esta entrega:
- Se añadió CartierDashboardView.swift con la distribución oscura, cyan y seis categorías.
- Se añadió CartierWallpaper.imageset al catálogo de assets.
- PatchProjectsView ahora filtra los siete paquetes existentes por categoría y presenta etiquetas visibles; la lógica de activación/restauración existente no se reescribió.
- Se añadió una conexión AVAudioPlayer al recurso CartierAudio.mp3.

Límite de verificación:
Este ZIP no contiene un .xcodeproj, .xcworkspace ni project.yml. Por ello no es posible comprobar aquí la pertenencia de los nuevos archivos al target, la copia del MP3 al bundle, compilar la app ni probar el audio/switches en un iPhone. En Xcode se debe añadir CartierDashboardView.swift al target y CartierAudio.mp3 a Copy Bundle Resources. No se afirma que la app esté compilada o que esas pruebas se hayan superado.
