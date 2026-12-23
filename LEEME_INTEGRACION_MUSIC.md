# Music integrado sobre la segunda base (Phantom / 3106)

Esta entrega es un **proyecto fuente de iPhone**, no una web ni un IPA instalado. La base principal sigue siendo `Encriptaciones_sakk_code_C_phantom.zip` (3106, versión 3.2.8). Se le añadieron las funciones de `Music-ROJ4-v6-GitHub-corregido-66.zip`, sin sustituir sus servicios nuevos por los antiguos.

## Qué se integró

- Pantalla de acceso, sesión Keychain y cliente de licencias originales de Music; carga después del acceso manual.
- Reproductor con los cuatro audios originales, canción inicial, controles anterior/reproducir/pausa/siguiente, búsqueda, importación y eliminación de música.
- Menú Music con personaje, escenario y selección HEAD, NECK y CHEST; cuatro hologramas y sus miniaturas.
- Los diez paquetes de MenuPackages, su catálogo y los cinco archivos de ProtectedPackages, sin modificar sus bytes.
- Las acciones de Atajos ACTIVAR PRODUCTO, DESACTIVAR PRODUCTO y ABRIR FREE FIRE. Guardar conserva la selección y ofrece la guía del atajo personal; si el usuario ya confirmó haberlo creado, intenta ejecutarlo.
- Ajustes Music: apariencia, español/portugués/inglés y los idiomas anteriores, emparejamiento, importación/exportación del archivo autorizado y comprobación del túnel. Las pantallas nativas de la segunda base mantienen sus idiomas y ajustes propios.
- Botón **Paquetes incluidos** para los cuatro Avatar MAX y el holograma MAX compatible, sin intentar instalar alternativas superpuestas en la biblioteca general.
- Botón **Herramientas 3106** para sesiones administrador, que abre las pantallas completas originales: archivos, repositorios, paquetes, copias, herramientas y personalización. **Volver a Music** regresa al menú.
- Desbloqueo manual de acceso donde lo exige la segunda base. No se recupera la ejecución automática de la base vieja.

## Qué se conserva de la segunda base

Se conserva su identificador de instalación `com.qingtang.3106`, firma y permisos declarados, versión y mínimo iOS 16, idiomas originales (incluido coreano), política de compatibilidad y comprobación A10, servicios de acceso al dispositivo, migración, configuración `.3106cfg`, copias de seguridad y el formato de cifrado de parches versión 3 con lectura de versiones 1 y 2. Se han comprobado **184 archivos fuente** de esta base sin cambios.

La aplicación se muestra como **Music**, pero el proyecto/esquema/producto interno siguen siendo **3106**. No cambies el identificador pensando que es solo un texto visible: puede afectar a firma, acceso, datos y Keychain. La segunda base y Music tenían identidades diferentes; no se garantiza que una instalación nueva recupere automáticamente la licencia o los datos de una instalación con otro identificador.

## Parches y límites reales

- Solo puede elegirse una opción por grupo cuando reemplazan el mismo archivo. Las alternativas anteriores se restauran antes de cambiar; se mantienen las comprobaciones de restauración y las copias de la segunda base.
- DRAG y BALAS MÁGICAS siguen guardados como recursos y para restauración, tal como estaban en Music; no se reintrodujeron en el menú de selección actual.
- El holograma original de ProtectedPackages usa una envoltura de formato 9 no admitida por la segunda base. Se conserva intacto; para usarlo se selecciona la copia MAX_HOLOGRAM de formato 2 que **ya venía en Music**, cuyo contenido coincide exactamente con el original. No se debilita el lector nuevo para aceptar formatos desconocidos.
- Los paquetes Avatar cifrados se abren cuando se necesitan en su pantalla propia. No se importan masivamente en la biblioteca general, que rechaza proyectos con destinos superpuestos.
- La selección y el rojo del menú no prueban aplicación real. Los recibos originales determinan el estado aplicado.
- La curva de rendimiento conserva los valores de demostración que ya traía Music. No es telemetría real del juego ni una prueba de eficacia de los parches.
- No se añaden compatibilidad del dispositivo, permisos de sistema, técnicas de acceso ni garantías contra detección. El emparejamiento no modifica la política de compatibilidad nueva.
- Se conserva el comportamiento de licencias del ZIP Music, incluido su acceso local de prueba preexistente. No debe interpretarse ese modo como una licencia validada por el servidor ni como autenticación de producción reforzada. No se crearon ni activaron claves en ningún servicio.
- El cliente conserva el servicio HTTPS configurado en Music. No se verificó la disponibilidad ni se desplegó ese servicio. `cloudflare/` se conserva como código de prueba separado, no se ha conectado ni publicado. No introduzcas secretos en los archivos públicos.
- La configuración española y portuguesa de Music era parcial: los textos no traducidos usan el inglés de la segunda base.

## Compilar y obtener el IPA

### En un Mac

1. Abre `ThreeOneOSSix.xcodeproj` con Xcode y selecciona el esquema **3106**.
2. Configura la firma y los permisos compatibles con tu dispositivo, según las instrucciones originales de la segunda base.
3. La fase de compilación descarga la biblioteca de emparejamiento ausente (unos 91 MB) desde la revisión fijada en el script original y comprueba su SHA-256. Necesita conexión a Internet. La biblioteca grande no se incluye en el ZIP.
4. Compila primero y revisa los mensajes de Xcode. Después instala en un iPhone compatible y comprueba música, acceso, selección, Atajos, aplicación y restauración en datos propios con copia de seguridad.

### En GitHub

Sube **el contenido de esta carpeta** al repositorio, conservando `.github`, `ThreeOneOSSix`, `ThreeOneOSSix.xcodeproj`, `Vendor`, `scripts`, `Tests` y `tests`. Ejecuta el flujo **Build unsigned IPA**. El flujo conserva la compilación original 3106 y añade la dependencia de emparejamiento y las reglas de Music. Un IPA sin firmar todavía requiere firma e instalación posterior.

### Atajos

Crea un atajo personal con la acción **ACTIVAR PRODUCTO** de esta app y llámalo exactamente **ACTIVAR PRODUCTO**. Confírmalo desde la guía de Guardar. iOS puede pedir autorización; esta app no instala ni ejecuta silenciosamente un atajo personal. El menú de opciones permite configurar Guardar otra vez.

## Verificaciones realizadas aquí

- Seis pruebas de integración aprobadas: igualdad de recursos, conservación de fuentes de la segunda base, integridad/identificadores de catálogo, descifrado de los cuatro Avatar, equivalencia del holograma compatible e identidad/formatos de la segunda base.
- Los **36 archivos de recursos** comprobados de Music (incluidos catálogos y descripciones de imágenes) coinciden byte a byte con el ZIP de origen.
- Los cuatro audios se identifican y sus contenedores se leen correctamente: activación 4,18 s, desactivación 3,60 s, canción 54,54 s y bienvenida 3,44 s. No se ha comprobado su reproducción por altavoz en iPhone.
- Todas las referencias de fuentes y recursos de Xcode apuntan a archivos existentes. Hay una sola entrada `@main`.
- Análisis sintáctico de los 14 archivos Swift nuevos/modificados sin errores detectados por el analizador empleado. Esto **no sustituye** la compilación ni la comprobación de tipos con el SDK de iOS.
- Comprobaciones estáticas de protecciones de acceso aprobadas; 1.579 claves por idioma original alineadas, sin duplicados ni diferencias de formatos.
- Nueve de las once pruebas originales de paquetes de Music pasan. Dos no pueden completarse porque los nueve `.dm` de `patch-sources/normal/` **no estaban en el ZIP recibido**. Se conservan esas pruebas sin desactivarlas; no se reconstruyeron ni inventaron originales para hacerlas pasar. No hacen falta esos `.dm` para incluir los paquetes ya preparados.

## Pendiente, sin presentar como probado

Este entorno no tiene macOS, Xcode, compilador Swift ni SDK de iOS. **No se ha compilado el proyecto, no hay IPA generado y no se ha probado en iPhone.** Tampoco se verificaron las licencias remotas, firma, permisos efectivos, emparejamiento, enlace Free Fire ni ejecución de Atajos. Es necesario completar esas comprobaciones en Mac/iPhone antes de usarlo o distribuirlo.

Pruebas preparadas para Mac:

```sh
bash Tests/run_policy_tests.sh
python3 tests/run_product_policy_tests.py
python3 tests/run_pairing_policy_tests.py
python3 -m pip install cryptography
python3 -m unittest discover -s tests -p test_merge_integrity.py -v
```

La prueba de emparejamiento se ajustó para conservar el soporte iOS 27.2 que ya declara la segunda base, no el límite anterior de Music. Las pruebas originales de comparación con `.dm` requieren que se proporcionen esos archivos reales.

Los documentos originales de Music están separados en `docs/Music-original/`; pueden contener instrucciones históricas para el proyecto viejo. Para esta entrega usa esta guía. Se conservan las licencias y atribuciones originales.
