# Corrección de referencias Xcode y diagnóstico de compilación

## Qué se corrigió
- ThreeOneOSFive omitía ROJ4Sounds.swift del destino de compilación aunque MusicSession y otras fuentes lo usan. Ahora lo registra.
- ThreeOneOSSix registraba cinco archivos ProtectedPackages ausentes del ZIP. Se quitaron esas referencias, no se inventaron paquetes. Los paquetes MenuPackages incluidos se conservan.
- Ambos proyectos usan ahora la misma configuración del destino.
- El flujo conserva el código real de Xcode, guarda compilacion.log, errores.txt y compilacion.xcresult, y muestra las líneas relevantes en el resumen de la ejecución.
- El flujo sustituye la prueba histórica de app sin audio por una prueba de integridad Xcode. El ZIP recibido contiene sonidos y su reproductor; no se quitaron ni silenciaron. La prueba histórica se conserva en tests/test_no_audio.py para referencia, pero no describe esta entrega.

## Cómo subirlo
1. Extrae SENSI-ROJAS-revision-65.zip y sube su contenido al repositorio. No subas solo el ZIP: la carpeta .github/workflows también debe quedar en el repositorio.
2. Reemplaza el flujo anterior que muestra «Descomprimir y Compilar». Si sigue en otra carpeta o con otro nombre dentro de .github/workflows, retíralo para no ejecutar dos versiones distintas.
3. En Actions selecciona «SENSI — Compilar y mostrar errores» y usa Run workflow en la rama con estos cambios. No uses Re-run jobs de una ejecución vieja.
4. Si vuelve a fallar en compilación, el resumen mostrará el detalle. También puedes descargar el archivo «sensi-diagnostico» de Artifacts y adjuntarlo aquí, sin copiar texto.

## Verificación y límites
Tres pruebas de integridad Xcode pasaron. El YAML y la sintaxis de todos sus pasos se verificaron. Con un compilador simulado se comprobaron los códigos 0 y 65 y la generación del diagnóstico.
La compilación real requiere Xcode en macOS y no se ejecutó aquí. No se puede asegurar que estos sean todos los errores de la ejecución de la captura: esa imagen no muestra el mensaje del compilador. No se modificó la lógica de acceso, licencias ni paquetes.
