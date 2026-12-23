# Corrección para «ThreeOneOSFive.xcodeproj does not exist»

La captura indica que Xcode no encuentra el proyecto en la ruta utilizada durante esa ejecución. No permite distinguir si faltó subir la carpeta, si se ejecutó otro flujo o si se usó un directorio incorrecto.

## Qué contiene esta entrega
- El ZIP contiene los archivos directamente en su raíz, sin la carpeta exterior Music-ROJ4-v6.
- El flujo busca project.pbxproj y utiliza la ruta absoluta de la carpeta encontrada.
- Antes de compilar se comprueba que project.pbxproj existe.
- No se han cambiado las pantallas ni la lógica de la aplicación iOS.

## Cómo subirlo
1. Descomprime este ZIP en tu equipo. No subas el ZIP como un único archivo al repositorio.
2. Sube todo el contenido a la raíz del repositorio. Incluye la carpeta oculta .github, ThreeOneOSFive.xcodeproj (con project.pbxproj dentro), ThreeOneOSFive, Vendor y scripts.
3. Sustituye .github/workflows/build-ipa.yml por el de esta entrega. Si tienes otro flujo antiguo para compilar esta misma aplicación, desactívalo para no confundir sus resultados.
4. Comprueba en GitHub que puedes abrir ThreeOneOSFive.xcodeproj/project.pbxproj y .github/workflows/build-ipa.yml.
5. En Actions, ejecuta «Music iOS - IPA sin firmar» sobre la rama donde subiste estos archivos. En «Buscar proyecto Xcode» debe aparecer «Proyecto encontrado en:» seguido de una ruta.

## Verificación y límites
Se prueban la búsqueda y el argumento de ruta en un entorno local con el proyecto en la raíz y dentro de carpetas anidadas, incluidas rutas con espacios. La compilación iOS completa no se puede ejecutar aquí: requiere Xcode en macOS y debe comprobarse en GitHub Actions. Este cambio trata el error de ruta mostrado; no garantiza que no aparezcan otros errores después.
