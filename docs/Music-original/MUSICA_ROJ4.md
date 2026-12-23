# ROJ4 Music — reproductor en toda la app

- Barra de música "ROJ4 Music" visible en todas partes: pantalla de Key, menú de parches y pestañas (archivos, etc.). Fondo: la imagen roja de nota musical enviada (`MusicPlayerBackground`).
- Controles: anterior, play/pausa, siguiente y lupa.
- La lupa abre la lista. Arriba a la derecha, en lugar de "Cerrar", hay un botón **+** para agregar música propia desde Archivos (se copia dentro de la app). Se cierra deslizando hacia abajo.
- Dentro de la lista: tocar una canción la reproduce; el icono de papelera la quita; abajo hay "Buscar canción".
- Música de inicio por defecto: `Sounds/roj4_track_1.m4a` (tu audio IMG_0966), listada como "ROJ4 Track 1". Suena al abrir la app. Los usuarios pueden agregar otras y quitar esta.
- Código: `views/ROJ4MusicPlayer.swift`; se muestra desde `App.swift`.
- No se pudo compilar aquí (sin Xcode/Mac): compila y prueba en el iPhone.
