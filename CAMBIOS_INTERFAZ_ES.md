# SENSI ROJAS — Cambios de interfaz en español

## Revisión Patch Studio y versiones de iOS

- Ajustes ahora agrupa iOS 17, iOS 18, iOS 26 e iOS 27 en filas desplegables con las versiones y compilaciones visibles en las capturas suministradas. iOS 27 aparece abierto inicialmente.
- Las versiones incluidas como referencia que el código no admite se marcan como «No verificada». No se ampliaron los límites reales de compatibilidad ni se modificó el motor de activación.
- Parche V2 adopta el estilo azul de Patch Studio: cabecera, tarjetas numeradas, imagen del samurái, estado LISTO/ACTIVO y selección por tarjeta.
- El botón inferior queda fijo en V2 incluso al desplazarse o después de activar. Cambia entre «ACTIVAR PARCHE» y «DESACTIVAR PARCHE» y actúa sobre el módulo seleccionado.
- Se añadió `tests/test_interface_revision.py` con 6 comprobaciones y se incorporaron las pruebas de interfaz, activación directa e integridad al flujo de GitHub.
- La sintaxis de los cuatro archivos Swift modificados pasó `swiftc -frontend -parse`. Las 11 reglas del catálogo se ejecutaron con Swift; también pasaron las pruebas de activación directa e integridad (2 comprobaciones MAX omitidas porque sus paquetes opcionales no estaban en el ZIP original).
- Falta compilar y revisar la distribución visual en Xcode/iPhone; este entorno no incluye el SDK de iOS.

## Cambios incluidos

- HEAD se muestra como CABEZA, NECK como CUELLO y CHEST como PECHO. DRAG se muestra como ARRASTRE y se corrige BALAS MÁGICAS.
- Iconos: mira en CABEZA, persona en CUELLO, pulmones en PECHO, flecha ascendente en ARRASTRE y engranaje circular en BALAS MÁGICAS.
- Panel central V1 con placas angulares y luz azul, más brillo al confirmar una opción aplicada. Se conserva el personaje central original.
- Las tarjetas repetidas de V2 usan la foto del samurái azul enviada, sin recortarla ni alterar el personaje de Inicio.
- Se elimina la fila de tarjetas «Parche V1 / Parche V2 / Hologramas». Las tres secciones siguen disponibles desde el botón de menú superior.
- En Intel se añade «Tiempo restante» entre Clave y UDID. Se actualiza cada segundo con la fecha de vencimiento real de la sesión, en formato `0d 23h 53m 16s`. No copia ni fija el tiempo de la captura.
- Las licencias permanentes muestran «Permanente» y, si falta la fecha, se muestra «No disponible». El contador nunca muestra tiempos negativos.

## Lo que se conserva

Los códigos internos, UUID, recibos, catálogo y archivos binarios de los parches permanecen idénticos al ZIP recibido. No se crean nuevas funciones del juego ni se cambia la validación de licencia. Los parches de apuntado siguen siendo alternativas: solo uno puede estar activo a la vez.

## Comprobaciones realizadas

- Sintaxis Swift de los tres archivos modificados: correcta (`swiftc -frontend -parse`). Esto no sustituye una compilación completa con el SDK de iOS.
- 11 pruebas del nuevo contador ejecutadas con Swift, incluyendo días/horas/minutos/segundos, decremento, vencimiento, fecha ausente y licencia permanente.
- 26 pruebas existentes de reglas de producto y 9 de acceso: aprobadas.
- Pruebas existentes de recarga del menú e identidad de licencia: aprobadas.
- 20 comprobaciones Python de paquetes, integridad, activación directa y proyectos Xcode: aprobadas; 2 adicionales omitidas porque los recursos MAX opcionales no están incluidos en el original.
- La suite global de Python tiene dos fallos previos ajenos a esta solicitud: espera que no haya audio, pero el ZIP original incluye tres sonidos y un reproductor. No se eliminan sonidos sin que lo pidas.
- `Tests/run_policy_tests.sh` no puede ejecutarse completo aquí: requiere PlistBuddy de macOS. No se ha compilado, firmado ni ejecutado la app en Xcode, simulador o iPhone en este entorno.

## Cómo abrirlo

Este ZIP contiene el proyecto fuente, no un IPA instalable. Abre `ThreeOneOSSix.xcodeproj` en Xcode en un Mac y selecciona el esquema `3106`. La compilación y la prueba en iPhone siguen siendo necesarias para verificar la distribución visual y el funcionamiento en el dispositivo. Se conserva el flujo de compilación de GitHub del original y se añade a él la prueba del contador.

## Archivos de esta modificación

- `ThreeOneOSSix/views/MusicWorkspaceView.swift`
- `ThreeOneOSSix/views/ROJ4PatchMenu.swift`
- `ThreeOneOSSix/helpers/MusicSession.swift`
- `ThreeOneOSSix/Assets.xcassets/ROJ4PatchSamurai.imageset/Contents.json`
- `ThreeOneOSSix/Assets.xcassets/ROJ4PatchSamurai.imageset/Samurai.jpeg`
- `tests/license_time_tests.swift`
- `tests/run_license_time_tests.py`
- `.github/workflows/build-unsigned-ipa.yml`
- `AGENTS.md`
- Este documento.
\n\n## Acceso libre (23-12-2026)\n- La app inicia directamente en modo invitado; ya no muestra el formulario de key/UDID ni llama al servidor de licencias al entrar.\n- La sección Intel muestra acceso libre y usuario Invitado, sin exponer datos de licencia.\n- No se modificó el motor de parches ni la autorización interna de sus operaciones; este cambio elimina únicamente la barrera de key de entrada.\n