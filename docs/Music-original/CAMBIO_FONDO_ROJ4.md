# Fondo del menú de parches actualizado

- El fondo de la pantalla de parches (AIMBOT / HOLOGRAMA VIP) ahora es la fotografía
  monocromática proporcionada: `ThreeOneOSFive/Assets.xcassets/GhostPatchesBackground.imageset/GhostPatchesBackground.jpg`.
- No se cambió el código de la vista: `PatchProjectsView` sigue dibujando el asset
  `GhostPatchesBackground` con `scaledToFill`, escala 1.13 y desplazamiento vertical 45,
  más las capas oscuras de 0.28 y 0.38 que mantienen legible el texto.
- La pantalla de acceso/licencia y la de selección de juego conservan sus fondos
  `ROJ4LoginBackground` y `ROJ4GameBackground`.
- El fondo anterior quedó guardado fuera del proyecto como copia de respaldo.
- Compilación en Xcode y aspecto en iPhone pendientes de verificar.
