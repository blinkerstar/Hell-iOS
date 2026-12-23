# Music — Ajustes de iPhone

Este ZIP contiene el proyecto nativo modificado. No es una IPA compilada ni firmada y no actualiza la versión de iOS de tu teléfono.

## Qué se cambió

- Una sola pantalla de Ajustes para las dos entradas de la app, presentada como una hoja nativa con secciones agrupadas y acento naranja.
- Español, English y Português en Ajustes; Sistema, Claro y Oscuro con preferencias persistentes. Se conserva el diseño propio de las pantallas del menú y de la pantalla de arranque; elegir un tema no convierte sus imágenes o fondos negros en fondos blancos.
- Modelo y versión/build reales del dispositivo, incluidos los valores 27.2 cuando el iPhone los reporte. La versión de la app sigue siendo 1.1.1, separada de la versión del sistema.
- Emparejamiento autorizado con PIN real usando idevice y anuncio Bonjour. No se genera un código inventado ni un archivo de credenciales de demostración.
- Importación, exportación y eliminación de archivos RPPairing; se valida el formato con la biblioteca real antes de sustituir el archivo anterior.
- Comprobación del túnel con LocalDevVPN mediante autenticación RPPairing y negociación RSD. Es una comprobación puntual: libera el túnel al finalizar y no afirma que exista una conexión permanente.
- La compatibilidad del exploit conserva su política original. Emparejar NO convierte iOS 27.2 en una versión del exploit verificada.

## Abrir el proyecto

1. Descomprime el ZIP en un Mac con Xcode y abre `ThreeOneOSFive.xcodeproj`.
2. Selecciona un iPhone físico y configura tu firma y perfil de aprovisionamiento válidos para el proyecto. El identificador de la app se conserva del original; el perfil debe autorizarlo, o debes ajustarlo según tu método de instalación. El ZIP no incluye certificados de firma.
3. Esta entrega requiere **iOS 18 o posterior**: la biblioteca arm64 incluida declara iOS 18 como mínimo. Se ajustó el mínimo del proyecto para no enlazarla como si fuera compatible con iOS 16/17. Las versiones anteriores que aparecen en la lista de compatibilidad pertenecen a la política original del exploit, no al mínimo de instalación de esta entrega.
4. La biblioteca solo se enlaza al compilar para un iPhone físico. El simulador permite comprobar la interfaz, pero no generar ni validar un emparejamiento real.

## Crear el archivo en el iPhone

Este flujo está preparado para iOS 27 o posterior, pero **no se ha probado en un iPhone con iOS 27.2**. Que aparezca el botón no certifica que esa versión permita completarlo.

1. En el iPhone, abre Ajustes → Privacidad y seguridad → Modo de desarrollador. Actívalo y reinicia/confirma cuando el sistema lo pida. Si la opción no aparece, la app no puede activarla ni añadirla por su cuenta.
2. Regresa a Music → Ajustes y pulsa Emparejar en este iPhone. Permite Red local y Notificaciones cuando el sistema lo solicite.
3. Vuelve manualmente a Modo de desarrollador, selecciona Music si aparece como anfitrión e introduce el PIN que genere el intercambio. El PIN se muestra en Music y se envía en una notificación para verlo mientras estás en Ajustes.
4. Completa los pasos sin demorar: solo se solicita el tiempo de ejecución en segundo plano permitido por iOS. No se pide ubicación ni se reproduce audio silencioso para eludir este límite. Si el sistema suspende el proceso o la lista no muestra Music, vuelve a la app y reintenta, o usa la importación desde ordenador.
5. Tras la autorización y un resultado real del intercambio, la app guarda el archivo privado y habilita Exportar archivo de emparejamiento. No hay un archivo válido pregenerado en este ZIP: depende de tu iPhone y de tu autorización.

El botón Abrir ajustes de esta app utiliza el acceso público de iOS y abre solo los ajustes de Music. No puede abrir automáticamente la pantalla privada de Modo de desarrollador.

Cancelar cierra el anuncio y la conexión y despierta el lector nativo con una conexión local inválida. El botón de iniciar permanece bloqueado hasta que la biblioteca termine, para evitar dos intercambios simultáneos. Si una versión del sistema no libera la operación, cierra y vuelve a abrir Music.

## Usar LocalDevVPN

1. Instala y conecta LocalDevVPN por separado. Esta app no instala una VPN ni acepta permisos en tu nombre.
2. En los Ajustes de Music introduce la dirección que muestra LocalDevVPN; el valor inicial es `10.7.0.1`. También se acepta una dirección CIDR como `10.7.0.1/32`.
3. Pulsa Comprobar conexión. El texto Verificada solo aparece después de una respuesta autenticada y un RSD válido. El túnel se cierra al terminar y se muestra la hora de la comprobación; al cambiar de dirección o salir de la app se invalida ese resultado.
4. Un fallo puede indicar VPN desconectada, dirección incorrecta, archivo de otro dispositivo, autorización revocada o incompatibilidad del sistema. No se muestra una conexión simulada.

La integración no modifica el motor de activación del producto ni canaliza automáticamente las acciones existentes por el túnel. Esos mecanismos originales permanecen sin cambios y mantienen sus propios requisitos de acceso y compatibilidad.

## Importar desde ordenador

Genera un archivo **RPPairing** autorizado para este iPhone con una herramienta compatible, transfiérelo a Archivos mediante Finder o AirDrop e impórtalo en Music. Los archivos Lockdown tradicionales no equivalen a RPPairing y se rechazan si no son del formato esperado. El botón Recibir desde el ordenador (USB) muestra estas instrucciones; no pretende ejecutar un servidor USB dentro del teléfono.

## Seguridad

Las credenciales se guardan en Application Support, excluidas de copias de seguridad, con protección completa de archivos y permisos privados. El archivo no se envía a ningún servidor. Exportarlo es una acción explícita: contiene credenciales privadas de tu iPhone, no lo publiques ni lo envíes a otras personas. Borrar la copia en Music no revoca por sí solo la autorización guardada por iOS.

## Comprobaciones realizadas en esta entrega

- Sintaxis de todos los archivos Swift revisada con Swift 5.10.1.
- Tipos de las llamadas C de emparejamiento, serialización y túnel comprobados contra el encabezado real de idevice.
- 15 pruebas de las reglas de emparejamiento y direcciones del túnel aprobadas.
- 18 pruebas existentes de las reglas del producto aprobadas.
- Archivo de proyecto Xcode y plist analizados; los cuatro archivos nuevos están incluidos en Sources.
- Biblioteca examinada: arm64 para iPhone, iOS mínimo 18.0. Su origen y licencias se incluyen en Vendor/idevice y THIRD_PARTY_NOTICES.md.

**Pendiente:** compilación completa, firma y revisión visual en Xcode; pruebas en un iPhone físico de permisos, PIN, cancelación, importación/exportación y LocalDevVPN; compatibilidad real de iOS 27.2. No hay Xcode ni un iPhone conectado en este entorno. Las pruebas de sintaxis y de reglas no sustituyen esas comprobaciones.

### Prueba adicional de paquetes originales

También se ejecutó `tests/test_menu_packages.py`: no pudo completar las comparaciones de procedencia porque el ZIP original no incluye `patch-sources/normal/*.dm`. Se conservan las pruebas sin debilitarlas ni sustituir sus entradas; necesitan esos originales para ejecutarse por completo. Los paquetes binarios y catálogos de la app se compararon con el ZIP recibido y permanecen sin cambios.

## Subir a GitHub (versión ligera)

Esta versión no incluye `Vendor/idevice/libidevice_ffi.a` (91 MB), porque GitHub
no acepta archivos tan grandes. Se descarga sola al compilar, desde Locus en un
commit fijo, y se comprueba su huella SHA-256 (`scripts/descargar_idevice.sh`).

1. Descomprime el ZIP y sube el **contenido** de la carpeta `Music-ROJ4-v6` a la
   raíz del repositorio (no subas el ZIP como un solo archivo).
2. Desde el navegador, GitHub admite como máximo 100 archivos por subida:
   súbelo en varias tandas (por ejemplo, la carpeta `ThreeOneOSFive` sola y luego el resto).
3. Comprueba que existe `.github/workflows/build-ipa.yml`. Si la carpeta oculta
   `.github` no se subió, créala en GitHub con *Add file → Create new file*,
   escribe la ruta `.github/workflows/build-ipa.yml` y pega su contenido.
4. En **Actions**, ejecuta **Music iOS - IPA sin firmar** y descarga el artefacto
   `Music-iOS-unsigned` cuando termine. El IPA no está firmado.
5. En Xcode en un Mac la biblioteca también se descarga sola en la primera compilación
   (hace falta Internet), o puedes ejecutar `sh scripts/descargar_idevice.sh` antes.
