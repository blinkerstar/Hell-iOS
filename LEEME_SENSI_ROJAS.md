# SENSI ROJAS

## Cambios solicitados

- Nombre visible de la app: SENSI ROJAS (pantalla de inicio del iPhone, entrada, cabecera y ajustes).
- La imagen proporcionada se usa exclusivamente como icono de instalación. El componente interno AppLogo utiliza un símbolo genérico para que la imagen no aparezca dentro de las pantallas.
- Eliminados de los ajustes de External: GitHub, Cộng Đồng IOSVN y el bloque de Créditos de la captura. Se mantienen los otros enlaces sociales, no incluidos en la captura.
- Eliminados también el acceso a GitHub y a créditos desde los ajustes alternativos y la apertura oculta de atribución por pulsación prolongada. Se conservan LICENSE, NOTICE.md y las atribuciones legales del código.
- El acceso exige key y UDID. Acepta UDID de 40 caracteres hexadecimales o de 8 caracteres hexadecimales, guion y 16 caracteres hexadecimales.
- Se eliminó el acceso local que evitaba la validación del servidor. Todas las keys se envían ahora al servidor.
- Key y UDID se guardan juntos en el llavero privado de este iPhone, no en archivos públicos. Las entradas antiguas que solo guardaban key requieren iniciar sesión de nuevo.

## Importante: servidor de licencias

Esta copia está configurada para usar `https://sensi-key-garden.lovable.app`, el panel ROJ4 API publicado. La activación, revalidación y el catálogo usan las rutas públicas existentes; la descarga se actualizó a `/api/public/patches/{id}/download` para que también valide key y UDID.

El cliente envía `device_id` con el UDID normalizado y también `udid`, y conserva el identificador de instalación anterior en `device_vendor_id`. El servidor comprueba que la key está autorizada para ese UDID en activación, revalidación, catálogo y descarga. Las keys vinculadas previamente a otro servidor o identificador no se importan a este panel.

Pedir un UDID escrito manualmente no demuestra por sí solo que pertenece físicamente al iPhone. No se promete una comprobación física del dispositivo ni seguridad adicional del servidor sin revisar su implementación. No se han utilizado keys reales para probar el acceso.

La carpeta `cloudflare/` contiene un servidor de pruebas que ya venía en el ZIP, no es el servidor configurado en la app. Se conserva sin desplegarlo ni cambiar sus rutas o sus datos.

## Compilar e instalar

Esta entrega contiene código fuente, no un IPA compilado o firmado. Abrir ThreeOneOSSix.xcodeproj con Xcode en un Mac, seleccionar el esquema 3106 y compilar. El nombre interno del esquema y el identificador del paquete se mantienen para conservar compatibilidad con los recursos y datos existentes.

El flujo existente de GitHub Actions también incluye ahora las pruebas de las reglas de acceso. Para instalar en un iPhone se necesita la firma correspondiente.

## Comprobaciones

- `python3 tests/run_sensi_access_tests.py`: ejecuta la política Swift real de key y UDID (requiere Swift con Foundation).
- `python3 tests/run_product_policy_tests.py`: reglas originales del producto.
- `python3 tests/run_pairing_policy_tests.py`: reglas originales de emparejamiento.
- `python3 -m unittest discover -s tests -p test_merge_integrity.py`: integridad de recursos y preservación de fuentes, con modificaciones solicitadas documentadas en docs/SENSI_ROJAS_CHANGES.json.

Las pruebas de comparación con archivos `.dm` de `test_menu_packages.py` no se pueden completar: la carpeta patch-sources/normal no estaba incluida en el ZIP original. No se han inventado ni reemplazado esos archivos.

No se ha compilado con el SDK de iOS, ejecutado en un iPhone, generado un IPA ni verificado una licencia real contra el servidor.

### Resultado de esta entrega

- 9 comprobaciones de key y UDID aprobadas, ejecutando la política Swift real.
- 18 pruebas originales de reglas del producto aprobadas.
- 15 pruebas originales de emparejamiento aprobadas.
- 6 pruebas de integridad aprobadas.
- 9 pruebas disponibles de paquetes aprobadas. Las otras dos pruebas de ese archivo no se completan sin las fuentes `.dm` ausentes del ZIP original.
- Análisis sintáctico de los ocho archivos Swift modificados aprobado. Esto no sustituye la compilación con Xcode ni una prueba en iPhone.

## Revisión sin música ni audio

- Eliminados el reproductor inferior, la biblioteca, la búsqueda/importación de canciones y su imagen de fondo.
- Eliminados físicamente los cuatro archivos .m4a: canción, bienvenida, activación y desactivación.
- Eliminadas las reproducciones y los efectos sonoros de la propia app, también en las herramientas originales, junto con su interruptor de Ajustes.
- Se conservan las herramientas que editan archivos de otras apps; no reproducen música ni audio.
- Se mantienen nombre, icono, key y UDID. No se modificó el servidor de licencias.
- Las referencias históricas a Music en documentación y nombres internos no son un reproductor y no se han renombrado para evitar cambios ajenos al pedido.
- Esta revisión sigue siendo código fuente. No se compiló ni ejecutó en iPhone: requiere Xcode/macOS y firma para instalarla.

Comprobación de regresión: `python3 -m unittest discover -s tests -p test_no_audio.py`.

Resultado de la revisión sin audio: 4 pruebas de ausencia de audio/reproductor y referencias del proyecto, 6 de integridad, 9 de acceso, 18 de producto y 15 de emparejamiento aprobadas. Análisis sintáctico de todos los archivos Swift aprobado. La suite general Tests/run_policy_tests.sh depende de PlistBuddy/macOS y no se ejecutó completa aquí; no equivale a una compilación de iOS.

## Cambios de parches y menú (esta entrega)

- Menú de parches: fondo de luna y cascada, nuevo personaje recortado y barra inferior ROJAS / Compatibilidad / Configuración.
- Eliminada la sección PERFORMANCE CURVE.
- El menú de tres puntos solo contiene «Actualizar»: vuelve a leer y verificar los parches incluidos (sirve para reintentar tras un error) sin aplicarlos ni desactivarlos.
- Parches originales incluidos sin modificar: HEAD, NECK, CHEST y el único holograma HOLO_ARMA_AZUL (miniatura IMG_1111).
- No compilado con Xcode ni probado en un iPhone.
