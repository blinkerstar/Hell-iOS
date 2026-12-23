# Ajustes simplificados

- Quitadas las opciones «Recibir desde el ordenador (USB)» y «Abrir ajustes de esta app».
- Quitados los párrafos de ayuda de VPN, instrucciones de emparejamiento, limitaciones y pie del archivo privado.
- Se conservan el código PIN, los estados y errores del proceso, importar, exportar y eliminar el archivo.
- Ambos accesos a Ajustes usan la misma pantalla.
- Los desplegables iOS 17, 18, 26 y 27 muestran más detalle, sin cambiar SupportPolicy ni ampliar compatibilidad.
- «x» agrupa todas las revisiones aceptadas por el código, no afirma que exista cada número de revisión. No se inventaron números de compilación.
- iOS 17 sigue excluyendo A10. iOS 18 se detiene en 18.7.1. iOS 27.3 sigue limitado a beta 1, build 24C5037i. Por eso no se copiaron como compatibles todas las filas del video.

## Verificación

Pasan la alineación de idiomas, las comprobaciones estáticas del sandbox y las pruebas Python de ausencia de audio e integridad de integración.
La batería completa de Python no puede pasar: el ZIP original no incluye patch-sources/normal/*.dm que necesitan las pruebas de paquetes. No se alteraron esos paquetes.
No se han ejecutado las pruebas Swift, la compilación Release ni una prueba en iPhone: este entorno no tiene Swift/Xcode ni PlistBuddy. El script general de políticas se detiene al faltar PlistBuddy.

## Entrega

Este ZIP contiene el proyecto fuente, no un IPA compilado. Para comprobar el resultado visual y generar el instalador se necesita Xcode en macOS o el flujo de compilación que ya incluye el proyecto. El archivo debe firmarse antes de instalarlo.
