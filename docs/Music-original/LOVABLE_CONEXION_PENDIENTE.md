# ROJ4 iOS — conexión configurada

`PantherAPIBaseURL` en `ThreeOneOSFive/Info.plist` está configurado como:
`https://roj4-keykeeper.lovable.app`

La app usa las rutas públicas `POST /api/public/activate` y `POST /api/public/patches`. Ya no utiliza las rutas del servidor Cloudflare anterior para entrar con una key.

La activación envía el identificador, el nombre, el modelo y la versión de iOS del teléfono. El panel web registra esos datos y aplica el límite de dispositivos de cada key.

La conexión se probó con una key temporal: la activación respondió correctamente y un dispositivo adicional fue rechazado al superar el límite. La key temporal se eliminó después de la prueba.

Para generar la app, abre `ThreeOneOSFive.xcodeproj` en Xcode y compila el proyecto. La compilación y la prueba en un iPhone real siguen pendientes porque este entorno no tiene Xcode.

La carpeta `cloudflare/` se conserva solo como referencia de la versión anterior; no se usa con esta conexión.
No subas claves privadas ni credenciales a GitHub.
