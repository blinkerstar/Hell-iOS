# Pantallas ROJ4 EXTERNAL — fondos de referencia

- Acceso: fotografía monocromática reconstruida sin textos a partir de la captura, logotipo ROJ4 EXTERNAL, panel de licencia y botón INGRESAR rojos.
- Selección: fondo de joyería, avatar de la referencia, logotipo, indicador verde EN LÍNEA e imágenes de Free Fire y Free Fire MAX con bordes cian y violeta.
- Los campos, pegar, mostrar/ocultar licencia y envío siguen siendo controles reales, no una captura plana.
- Se conservan las llamadas originales de activación, roles, selección de juego, archivos, paquetes, sonidos, servidor y workflows de GitHub Actions.
- Las imágenes se incluyen en Assets.xcassets para funcionar sin descargar fondos.
- El fondo y el logotipo se reconstruyeron desde capturas; no son los originales separados ni una copia píxel por píxel.

## Comprobación pendiente
No hay Xcode, SDK de iOS ni simulador en este entorno. Se revisó la integridad del ZIP y las referencias de imágenes, pero NO se compiló ni se probó en un iPhone. Compila en macOS/Xcode o con el workflow original de GitHub Actions y revisa ambas pantallas.

## Subir a GitHub
Descomprime el ZIP y sube su contenido a la raíz del repositorio, reemplazando los archivos existentes. Incluye la carpeta oculta `.github` para conservar los workflows. El ZIP contiene el proyecto fuente, no un IPA compilado.
