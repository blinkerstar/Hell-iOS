# ROJ4 iOS — API conectada

Servidor: https://roj4-keykeeper.lovable.app
Endpoints usados por la app: POST /api/public/activate y POST /api/public/patches.
La app envía `key`, `device_id`, `device_name`, `device_model` e `ios_version`; interpreta `role: user/admin` y `menus: patches/all`.
Las rutas públicas permiten validar la key aunque el acceso al panel web sea privado. La key y el dispositivo se verifican en cada solicitud.
El catálogo admite `id`, `name`, `description`, `version`, `category`, `download_url`; actualmente la web devuelve una lista vacía.
No se incluyen claves secretas en el ZIP. Las keys deben crearse desde el panel web de ROJ4.
Prueba realizada el 5 de diciembre de 2026: activación correcta, registro de un dispositivo y rechazo de un segundo dispositivo cuando la key permite solo uno.
Pendiente: compilar y probar el proyecto en Xcode y en un iPhone real; este entorno no dispone de Xcode.
Nota: la app usa identifierForVendor, que puede cambiar al desinstalar todas las apps del mismo proveedor.
