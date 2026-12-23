# Conexión SENSI ROJAS ↔ ROJ4 API

Esta copia del código fuente ya apunta al panel publicado:

- Servidor: `https://sensi-key-garden.lovable.app`
- Activación y revalidación: `POST /api/public/activate`
- Catálogo privado: `POST /api/public/patches`
- Descarga privada: `POST /api/public/patches/{id}/download`

La app envía la key y el UDID normalizado en cada solicitud. El servidor comprueba la licencia, el dispositivo, los bloqueos, el estado de la app y el modo mantenimiento antes de autorizar.

## Compilar e instalar

1. Abre `ThreeOneOSSix.xcodeproj` con Xcode en un Mac.
2. Selecciona el esquema `3106` y el destino de tu iPhone.
3. Compila, firma e instala la app con tu configuración habitual.
4. Genera una key desde el panel web e introdúcela en la app junto con el UDID del iPhone.

Esta entrega contiene código fuente, no una IPA compilada o firmada. La conexión desde un iPhone real todavía debe probarse después de compilar e instalar.

## Comprobación estática

```bash
python3 -m unittest tests/test_roj4_connection.py
```

Esta comprobación verifica la dirección y las rutas configuradas; no sustituye una compilación con Xcode ni una prueba en un iPhone.
