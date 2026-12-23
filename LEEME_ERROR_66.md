# Corrección del error 66 de GitHub Actions

La captura muestra `ThreeOneOSFive.xcodeproj does not exist`: el flujo antiguo ejecuta Xcode desde una carpeta que no contiene el proyecto.

## Instalación recomendada
1. Descomprime este ZIP en tu equipo.
2. Sube el CONTENIDO de SENSI-ROJAS-ESPANOL a la raíz del repositorio, incluyendo .github (puede estar oculta). Conserva ambas carpetas .xcodeproj completas.
3. Sustituye .github/workflows/build-unsigned-ipa.yml por el incluido. Si el flujo antiguo «Descomprimir y Compilar» está en otro archivo de .github/workflows, elimínalo o desactívalo en Actions para que no siga ejecutándose.
4. Abre Actions → SENSI — Corregido error 66 → Run workflow, y selecciona la rama actualizada (main o 3106). No pulses Re-run jobs en la ejecución vieja, porque reutiliza su versión anterior.
5. En «Buscar proyecto Xcode» debe aparecer la ruta absoluta de un proyecto existente. Todas las llamadas a Xcode usan esa ruta.

## Si prefieres subir el código como ZIP
Sube el ZIP de fuentes y, por separado, instala el archivo build-unsigned-ipa.yml entregado en .github/workflows/build-unsigned-ipa.yml del repositorio. GitHub NO ejecuta los flujos que solo están dentro de un ZIP. El flujo instalado encuentra y extrae el ZIP aunque esté en subcarpetas.

## Cambios y comprobaciones
- Se mantiene el descubrimiento automático del proyecto y se descartan proyectos sin las fuentes de la app a su lado.
- Se amplía la búsqueda de archivos ZIP a subcarpetas de cualquier profundidad.
- Se conservan las comprobaciones de rutas inseguras y enlaces simbólicos de los ZIP.
- Se habilita el permiso de ejecución de la comprobación de traducciones, que el ZIP original no conserva.
- Se añaden pruebas que ejecutan el buscador con carpetas y ZIP reales, incluidos nombres con espacios, archivos incompletos y rutas inseguras.
- No se cambia la interfaz, las licencias, los paquetes ni los archivos Swift.

La compilación real de iOS requiere Xcode en macOS; no se ha ejecutado aquí. Esta entrega corrige la selección de ruta y permite guardar el diagnóstico si aparece otro error durante la compilación.
