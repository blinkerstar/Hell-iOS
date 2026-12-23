# SENSI ROJAS — HOLO_RADIOACTIVO e interruptores azules

Esta entrega contiene el proyecto original de iPhone modificado. No es una versión web ni una IPA compilada o firmada.

## Abrir e instalar

1. Descomprime el ZIP en un Mac.
2. Abre `ThreeOneOSSix.xcodeproj` y selecciona el esquema `3106`.
3. Configura tu equipo de firma y el iPhone de destino en Xcode.
4. Compila e instala. Prueba las opciones con una key autorizada y los permisos que ya requiere el proyecto original.

El proyecto también conserva `ThreeOneOSFive.xcodeproj`, con la misma configuración. El ZIP mantiene los archivos directamente en la raíz y el flujo de GitHub existente.

## Cambios de esta revisión

- La foto amarilla suministrada sustituye al arma azul en todas las vistas del holograma. Su nombre visible es `HOLO_RADIOACTIVO`.
- Se conserva el identificador interno anterior `HOLO_ARMA_AZUL` y su UUID para mantener compatibles la configuración y las copias de restauración. Se cambió la presentación, no el efecto del parche dentro del juego: no se suministró un paquete nuevo de arma radioactiva.
- Personaje de Parches recoloreado completamente en azul mediante edición con IA: ropa, piel, gorra, zapatos y accesorios. Es una edición de la imagen del personaje original.
- Fondo de Parches: la imagen de plataforma azul `IMG_1162.jpeg` suministrada, sin reemplazarla por una generación.
- Interruptores nativos azules en V1, V2 y Hologramas. Cada cambio llama al controlador original dentro de la app; ya no hay que pulsar Guardar. Las tarjetas de categoría solo cambian la vista.
- Los interruptores muestran el estado de los recibos de aplicación, no una selección guardada que todavía no se aplicó. Se bloquean mientras termina una operación y se muestra el error si falla.
- HEAD, NECK, CHEST, DRAG y BALAS MEGICA siguen siendo alternativas sobre el mismo archivo: solo puede estar activo uno. El holograma es independiente. Apagar la última opción restaura los paquetes y borra la configuración guardada únicamente tras la restauración correcta.
- Quitados el contador de la cabecera, la ventana de licencia de V2 y la fila Tiempo restante de Intel. Se mantienen el vencimiento real y las comprobaciones de key/UDID y de licencia al activar.
- Quitados Actualizar del menú y del aviso, el acceso superior de Configuración y los botones Configuración y Ver compatibilidad de iOS de Intel. Se conservan las preferencias y comprobaciones internas necesarias para las herramientas originales.
- Se mantienen icono, identidad, contactos, servidor configurado, sonidos y motor de aplicación/restauración originales.

## Archivos binarios: alcance de la protección

Los seis paquetes instalados se guardan en contenedores `.bin` con nombres UUID y cifrado autenticado AES-GCM. La app los abre en memoria, comprueba el SHA256 original y después usa el lector de paquetes existente. Los enlaces de descarga originales ya no están en el catálogo instalado.

Los originales permanecen byte por byte en `SourcePackages`, fuera de los recursos de ambos proyectos Xcode. Esa carpeta y sus enlaces de procedencia se entregan al propietario para mantenimiento; no debe añadirse al target ni distribuirse a usuarios finales como si fuera la app instalable.

**Esto dificulta la extracción directa; no impide copiar ni analizar los parches.** La clave necesaria para abrir los contenedores está en el cliente, por lo que un analista puede recuperarla. No se inyectó código desconocido ni se promete protección anticopia. La app debe poder leer los datos y aplicarlos, así que también pueden observarse durante su ejecución. No se modificó el servidor ni se añadió un servicio de distribución de parches.

Para regenerar contenedores: `python3 scripts/prepare_menu_packages.py` (requiere Python y `cryptography`). El script parte de `SourcePackages`, verifica sus hashes originales y envuelve los bytes sin cambiar su contenido. Después hay que actualizar los hashes del registro de cambios si se usa la prueba histórica de integración.

## Paquetes incluidos: FLOURITE (Free Fire MAX)

La pantalla «Paquetes incluidos» muestra FLOURITE con un interruptor azul para activarlo o desactivarlo (exige key verificada para activar; restaurar siempre se permite). Debajo aparece la KEY `@khatri_ashok04` con el botón «Copiar», que la envía al portapapeles. El paquete es el original de ROJAS FLOURITE.3106 (hash SHA-256 en `SourcePackages/provenance.json`), va cifrado como contenedor binario y **solo** para Free Fire MAX; no entra en el catálogo del Free Fire normal.

## Comprobaciones de esta revisión

- 26 pruebas Swift de reglas de selección y restauración: aprobadas, incluidas 6 nuevas de interruptores.
- 6 pruebas Swift de recarga del catálogo: aprobadas.
- 28 comprobaciones Python: 26 aprobadas y 2 omitidas por paquetes MAX ausentes también en el original. Cubren integridad, conexión configurada, Xcode, activación directa y contenedores binarios.
- Los seis contenedores se descifran al paquete original exacto. Se comprueba el rechazo de alteraciones y de cambio de identidad del contenedor.
- Análisis sintáctico Swift de los tres archivos de código modificados: aprobado. No equivale a comprobar los tipos con el SDK de iOS.
- Imagen azul inspeccionada y fotos de arma y plataforma verificadas contra los adjuntos.

La búsqueda completa Python ejecuta 32 pruebas: 28 aprobadas, 2 omitidas y 2 fallidas históricas de `test_no_audio.py`, que exigen no tener sonidos. Los sonidos ya estaban en el ZIP recibido y se conservaron; esas dos pruebas no describen esta solicitud.

Las pruebas adicionales de acceso/nombre de licencia no se pudieron ejecutar aquí por las bibliotecas Foundation/Dispatch del entorno Swift Linux. Su código de acceso no se cambió. `Tests/run_policy_tests.sh` necesita `PlistBuddy` de macOS y no pudo completarse aquí.

## Pendiente en Mac/iPhone

No se ha podido compilar con Xcode, firmar, instalar ni abrir esta app nativa aquí. La vista previa web de Lovable no muestra esta entrega.

Antes de distribuirla:
- Ejecuta `bash Tests/run_policy_tests.sh` en el Mac y compila el esquema `3106` en Release.
- Comprueba la distribución visual en iPhone pequeño y con letra ampliada.
- Prueba cada interruptor, cambio entre alternativas y restauración, con una key autorizada y permisos válidos.
- Comprueba el vencimiento, reconexión y los errores sin red o sin permisos. Ocultar el contador no desactiva la caducidad.
- Confirma el nombre real devuelto por el servidor: si no lo envía, Intel conserva «El servidor no devolvió el nombre»; no se inventa una identidad.

Conserva LICENSE y NOTICE.md al redistribuir el código fuente.
