# Prívate — integración de PATCH Hs

## Nuevos PATCH recibidos

| Nombre visual | Categoría | Sección | Archivo original preservado |
|---|---|---|---|
| Hs private (Salas) | Hs | Hs + Antena | HS_PRIVATE_SALAS.3105 |
| Hs alto 2.0 | Hs | Hs | HS_ALTO_20.3105 |
| Hs bajo 2.0 | Hs | Hs | HS_BAJO_20.3105 |
| Hs magic 2.0 | Hs | Hs | HS_MAGIC_20.3105 |

Los cuatro archivos originales se conservan byte por byte en `MenuPackages/Originals/`.
Sus encabezados `3105PATCH`, schema 2, payloads cifrados y digests de reemplazo fueron
verificados. Todos comparten el mismo `packageID`, `ruleID` y destino:
`com.dts.freefireth/Documents/contentcache/Compulsory/ios/gameassetbundles/avatar/assetindexer.dPZCmLmuumo4oaLW5H6oNbHz1EI~3D`.

El `packageID` compartido impedía registrarlos como cuatro entradas distintas porque el
catálogo y las transacciones identifican cada proyecto mediante ese UUID. Para resolver
la colisión sin cambiar el parche funcional, cada copia empaquetada recibe un UUID de
proyecto/catálogo único y se vuelve a sellar su envoltura autenticada. Se conservan el
`ruleID`, la ruta de destino, el nombre de reemplazo y los bytes exactos de
`replacementData`. Los originales sin modificar permanecen en `Originals`.

Los cuatro PATCH pertenecen al grupo exclusivo `aimbot`: activar uno restaura primero
cualquier otra alternativa Hs activa. Apagarlo restaura su copia de seguridad mediante
`DevicePatchService`. El estado mostrado se deriva de recibos de transacción, no de un
cambio visual optimista.

## Interfaz

- La categoría Hs muestra las secciones `Hs` y `Hs + Antena`.
- Los interruptores están conectados al catálogo real y a `ROJ4NormalMenuStore`.
- La sección Hologramas muestra los cinco paquetes de armas que ya existían.
- Los iconos de esta pantalla usan SF Symbols monocromáticos.
- Se eliminó el control de apariencia claro/oscuro de Prívate y la preferencia global
  de apariencia que lo alimentaba.

## Configuración y limitaciones

La información del modelo y versión de iOS se lee localmente del dispositivo y se
actualiza al entrar en Config o volver la app al primer plano. El ZIP base no contiene
un cliente de cuenta/autenticación ni un proveedor/API de licencias que pueda consultar
estado remoto. Por eso la interfaz informa que no hay cuenta vinculada y que el proveedor
de licencias no está configurado; no simula una validación en tiempo real. Para conectar
ese estado real se requiere el endpoint y el contrato de respuesta del servicio de
licencias/cuentas.

## Validación realizada

- Los cuatro originales se compararon byte por byte con sus copias en `Originals`.
- Los cuatro paquetes schema 2 fueron abiertos y autenticados mediante AES-GCM.
- Se verificaron los cuatro digests SHA-256 de `replacementData`.
- Se comprobó que los 15 registros del catálogo tienen UUID y slots únicos.
- Se comprobó que los 10 PATCH Hs comparten el mismo destino y por tanto son alternativas.
- Se comprobó sintaxis Swift de los archivos modificados con `swiftc -frontend -parse`.

La compilación Xcode, el acceso al contenedor de Free Fire, la aplicación/restauración real
en iPhone y la vista previa ejecutándose en iOS no se pudieron probar en este entorno.
