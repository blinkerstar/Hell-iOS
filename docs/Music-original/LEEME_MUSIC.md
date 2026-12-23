# Music — fondo negro, menú de parches y Atajos

Este ZIP contiene el proyecto fuente de iPhone modificado. No es un IPA y no se instala directamente en el iPhone. No se ha convertido en una web ni en una app nativa alojada en Lovable.

## Aspecto y selección
- Acceso con fondo negro liso, título Music e imagen roja ROJ4 original pequeña y centrada justo debajo del campo de Key. La pantalla inicial muestra una nota musical.
- Menú con HEAD arriba a la izquierda, NECK a la derecha y CHEST abajo a la izquierda, con líneas y resaltado rojo en la zona elegida.
- Fondo azul con montañas, halo y plataforma recreado a partir de la captura. No es una extracción exacta de ese escenario. Conserva el samurái de tu ZIP con su fondo negro exterior eliminado.
- Dos miniaturas de hologramas junto al personaje, flechas, deslizamiento lateral y selector de cuatro miniaturas. Conserva los cuatro diseños que ya estaban en tu ZIP; no se han inventado paquetes para los diseños de la captura.
- La selección queda pendiente. Pulsar sobre un parche ya no modifica el juego inmediatamente. «Guardar» conserva la selección para que la aplique Atajos.
- El indicador rojo significa selección, no éxito. «Aplicado» solo aparece a partir de los recibos de la operación existente.
- El catálogo original solo permite un parche de puntería y un holograma simultáneos porque las alternativas de cada grupo reemplazan el mismo archivo. Se mantiene esta restricción.

## Atajos: primera configuración
1. Compila e instala esta versión en el iPhone y ábrela.
2. Entra con tu licencia habitual. Selecciona un parche o un holograma y pulsa el icono rojo «Guardar».
3. La primera vez aparece una guía con el botón oficial para abrir la página de esta app en Atajos. Allí se ofrecen las acciones **ABRIR FREE FIRE**, **DESACTIVAR PRODUCTO** y **ACTIVAR PRODUCTO**.
4. Para que Guardar ejecute automáticamente a través de Atajos, crea un atajo personal con la acción **ACTIVAR PRODUCTO** de esta app y llámalo exactamente **ACTIVAR PRODUCTO**. No basta con que exista la acción de la app: el enlace de ejecución necesita un atajo personal con ese nombre.
5. Vuelve a la app y pulsa **Ya lo creé: activar en Atajos**. A partir de entonces, cada Guardar abrirá Atajos para ejecutar ese atajo. iOS puede pedir confirmación.
6. Si borras o renombras el atajo personal, usa el menú de tres puntos → **Configurar Guardar de nuevo**.

Apple no permite instalar y ejecutar silenciosamente un atajo personal sin intervención del usuario. No se incluye un archivo .shortcut sin firmar ni se simula la activación.

## Qué hace cada acción
- **ACTIVAR PRODUCTO**: abre esta app en primer plano, exige el dispositivo desbloqueado, verifica el acceso mediante la sesión original y aplica la selección guardada usando el catálogo y las copias existentes. Ejecutarla de nuevo no desactiva un producto que ya está aplicado.
- **DESACTIVAR PRODUCTO**: restaura los parches activos de este catálogo desde sus copias de seguridad. No elimina la configuración guardada. La restauración sigue disponible aunque venza la licencia.
- **ABRIR FREE FIRE**: intenta abrir `freefire://`. Depende de que tu versión instalada admita ese enlace; muestra un error si iOS no lo puede abrir.
- No se añaden permisos, compatibilidad del dispositivo ni métodos de acceso nuevos. Si la aplicación original no puede escribir en el juego en ese iPhone, Atajos tampoco podrá hacerlo.
- Si una operación falla parcialmente, no se anuncia éxito: el error pide revisar el menú y permite restaurar con DESACTIVAR PRODUCTO.

## Qué se conserva
Los archivos de paquetes, el catálogo JSON, las copias de seguridad, los métodos de aplicación/restauración, los archivos de acceso al dispositivo y el código de validación de licencia se conservan. Se conserva la entrada automática original con una licencia ya guardada. Buscar ID y Ropa no se añaden.

## Compilar
En un Mac con Xcode abre `ThreeOneOSFive.xcodeproj`, elige el esquema `3105` y configura la firma con tu cuenta y dispositivo. El proyecto conserva `.github/workflows/build-ipa.yml` para generar un IPA sin firmar, pero no se ha ejecutado esa tarea desde aquí. La instalación sigue necesitando compilar y firmar el IPA.

Las acciones de Atajos están en un archivo ya incluido en el destino de Xcode (`ROJ4MenuCatalog.swift`), sin depender de que se agregue manualmente un nuevo archivo de código al destino. Requieren iOS 16 o posterior, como el proyecto recibido.

## Comprobaciones y límites de esta entrega
- Se verifican el nombre visible Music en el plist y en ambas configuraciones de Xcode, los recursos de imagen y la integridad del ZIP.
- Se compara byte a byte la validación de licencia, todos los paquetes y el catálogo con el ZIP recibido; no se cambia su comportamiento.
- Los identificadores internos AppleTV y las claves de preferencias antiguas se conservan para no perder la configuración guardada; no son textos visibles en la app.
- Este entorno no dispone de Swift, macOS, SDK de iOS, Xcode ni iPhone. No se ha compilado ni probado la interfaz en un dispositivo. Las pruebas Swift existentes se conservan para ejecutarlas en un Mac.
- Se ejecutaron las 11 pruebas originales de paquetes: nueve pasan y dos no pueden completarse porque los archivos .dm de patch-sources/normal no forman parte del ZIP recibido. No se eliminaron ni debilitaron las pruebas.
- Para compilar, abre el proyecto en Xcode con el esquema 3105 o ejecuta el flujo build-ipa.yml en tu repositorio. La firma e instalación se realizan después.

Los documentos antiguos se conservan como historial; para esta entrega sigue esta guía.

## Cambio: solo cabeza, cuello y pecho
Se quitaron AIM DRAG y BALAS MÁGICAS del menú y de las opciones que se pueden guardar. Quedan HEAD, NECK y CHEST: al elegir una, la marca roja aparece en la cabeza, el cuello o el pecho del personaje. Los archivos de esos dos paquetes siguen dentro de la app sin cambios, solo para poder restaurarlos si una versión anterior los dejó aplicados.

## Pantalla de carga
- Al abrir la app: fondo negro, logo en el centro y una barra blanca fina abajo que se llena de izquierda a derecha (como en tu video), unos 3 segundos, y luego entra a la Key. No cambia la validación.
