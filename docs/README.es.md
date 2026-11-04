# Concept UI (`concept_ui`), guía en español

[English README](../README.md) | La referencia de la API está solo en inglés: [API.md](API.md)

Un paquete de UI gratuito para FiveM de Concept Studio: notificaciones, aviso de interacción `[E]`, barra de progreso (barra y círculo), diálogos de alerta y de entrada, menús context, list y radial, skill check y un ojo de ox_target rediseñado. Tres temas, cualquier color principal, un editor dentro del juego (`/editui`) y ocho idiomas. Las llamadas aceptan las mismas opciones que ox_lib, así que cambiar suele ser solo renombrar.

El chat es un resource aparte: [concept_chat](https://github.com/Concept-Studio-Scripts/concept_chat). concept_ui funciona con cualquier chat.

## Requisitos

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 o superior, iniciado antes que concept_ui. El manifest lo declara como dependencia, así que sin él concept_ui no arranca.
- Lo que pide el bridge: artifacts del servidor 6116 o superiores, OneSync, ox_lib y oxmysql (desde el bridge 1.1.0).
- El framework es opcional. ox_core, Qbox, QBCore y ESX funcionan a través del bridge, y un servidor sin framework también.
- Opcional, se detecta solo: ox_target, concept_hud, concept_chat.

## Instalación

1. Instala concept_bridge y lo que necesita.
2. Pon la carpeta `concept_ui` en `resources`. Deja el nombre `concept_ui`.
3. Orden en `server.cfg`:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # aquí tu framework y tu inventario
   ensure concept_bridge
   ensure concept_ui
   # aquí los scripts que usan concept_ui
   add_ace group.admin concept_ui.edit allow
   ```

4. Ejecuta una vez `cui_oxlib install` en la consola del servidor y reinicia. Así los scripts de ox_lib (ox_inventory, ox_doorlock, ...) también usan esta UI.
5. Con ox_target puedes copiar `extras/ox_target/web` encima de `ox_target/web` (guarda antes el original).
6. En el juego: `/cuidemo` muestra cada parte una vez y `/cstest` lo prueba todo y escribe `selftest_results.md`.

## Configuración

Al principio de `config.lua` está lo que casi todos los servidores cambian: `Config.Locale` (en, hu, de, es, fr, it, pl, pt), `Config.Accent` (color principal), `Config.Theme` (default, midnight, light), `Config.Scale` y `Config.Debug`. Más abajo: disposición, disposición con HUD, permiso del editor, sonidos, duración y número de notificaciones, el comando de demo y las opciones del parche de ox_lib.

`/editui` cambia el aspecto con vista previa en directo. Cada jugador guarda el suyo y los admins (`concept_ui.edit`) uno para todos. Un `theme.json` guardado manda sobre `config.lua`.

## Concept Bridge

El bridge le dice a concept_ui qué framework hay (se ve en la línea de arranque y en el informe de `/cstest`), por eso concept_ui no lleva código de framework propio. `dependency` en FiveM no comprueba versiones, así que un bridge antiguo no se detecta al arrancar: usa 1.0.0 o superior. Desde la próxima versión del bridge, el bridge elige concept_ui solo para notificaciones, help text, barra de progreso, menús y diálogos de entrada.

## Notificaciones del framework

`cui_framework install` en la consola del servidor añade una línea al principio de `QBCore.Functions.Notify` y `ESX.ShowNotification` (y hace también `cui_oxlib install`), para que esas notificaciones salgan en concept_ui. Después reinicia el servidor. `cui_framework status` muestra qué está cubierto y `cui_framework uninstall` lo deshace. Antes se guarda una copia de los archivos en `backups`; tras actualizar el framework, ejecútalo de nuevo. En ESX, en lugar del parche puedes usar `extras/esx_notify` en vez del `esx_notify` original. `Config.Takeover` lo desactiva por framework. Toda la interfaz se escala con la resolución de pantalla (base 1920 × 1080).

## Compatibilidad

ox_core, Qbox, QBCore, ESX y servidores sin framework, a través del bridge. Llamadas de ox_lib: `cui_oxlib install`, en cualquier versión de ox_lib. Formato de notificación de ESX y QBCore: `exports.concept_ui:Notify(msg, type, ms)`. Detalles: [OX_LIB_COVERAGE.md](OX_LIB_COVERAGE.md).

<!-- config-reference -->
## Referencia de configuración

Cada ajuste de `config.lua`. Los comentarios del archivo lo explican con más detalle.

| Clave | Por defecto | Qué hace |
|---|---|---|
| `Config.Locale` | `'en'` | Idioma (en, hu, de, fr, es, it, pl, pt) |
| `Config.Accent` | `'#0055c4'` | Color principal, también para concept_chat |
| `Config.Theme` | `{ preset = 'default' }` | Tema inicial: preset, background, opacity, radius |
| `Config.Scale` | `1.0` | Tamaño de la UI |
| `Config.Debug` | `false` | Más líneas en consola y /uitest |
| `Config.Layout` | `see config` | Posición de cada parte (notify, textui, progress, circle, context, skill, menu) |
| `Config.HudLayout` | `see config` | Cambios de Layout mientras corre concept_hud; false = ignorar el HUD |
| `Config.HideOnPause` | `true` | Ocultar con el menú de pausa |
| `Config.FollowHud` | `true` | Ocultar mientras concept_hud está bloqueado |
| `Config.EditPermission` | `'concept_ui.edit'` | ACE que puede guardar el aspecto para todos en /editui |
| `Config.PlayerThemes` | `true` | Los jugadores guardan su propio aspecto; false = /editui solo admin |
| `Config.FontAwesome` | `true` | Cargar iconos Font Awesome (si no, los integrados) |
| `Config.Colors` | `success, error, warning, info` | Color por tipo de notificación (hex); sin primary se usa Accent |
| `Config.Duration` | `5000` | Duración en ms si la llamada no indica una |
| `Config.MaxVisible` | `5` | Notificaciones visibles a la vez por esquina |
| `Config.Stack` | `true` | Una repetición muestra un contador x2 |
| `Config.Sound` | `enabled, volume, events` | Sonidos: enabled, volume y cada evento (notify, error, open, close, move, select) |
| `Config.Progress` | `{ cancelControl = 73, cancelKeyLabel = 'X' }` | Tecla que cancela la barra de progreso y su texto |
| `Config.Radial` | `{ enabled = true, key = 'z', hold = false }` | Menú radial sí/no, tecla, mantener para abrir |
| `Config.Text` | `{}` | Cambiar palabras del archivo de idioma |
| `Config.Demo` | `{ command = 'cuidemo', permission = 'concept_ui.edit' }` | Comando /cuidemo y su ACE; false lo quita |
| `Config.Selftest` | `{ enabled = true, command = 'cuitest', combined = 'cstest', permission = 'concept_ui.edit' }` | Autotest /cuitest y /cstest, escribe selftest_results.md/.json |
| `Config.OxLibAutoPatch` | `false` | Ejecuta cui_oxlib install al iniciar |
| `Config.OxLibHint` | `true` | Aviso en consola mientras ox_lib dibuja su UI |
| `Config.Takeover` | `{ qb = true, esx = true, oxlib = true }` | Qué UIs de framework toma cui_framework; false = no tocar |
<!-- /config-reference -->

## Preguntas frecuentes y problemas

- concept_ui no arranca y la consola dice `Could not find dependency concept_bridge`: falta el bridge, su carpeta tiene otro nombre o se paró con un error. Llama a la carpeta `concept_bridge`, pon `ensure concept_bridge` encima de `ensure concept_ui` y mira los errores del propio bridge (suele faltar ox_lib, oxmysql o OneSync).
- La línea de arranque dice `framework: none`: el bridge no encontró framework. En un servidor sin framework es correcto; si no, inicia el framework antes del bridge.
- Los scripts de ox siguen con el aspecto de ox_lib: `cui_oxlib install` y reinicia. Tras actualizar ox_lib, otra vez, o `Config.OxLibAutoPatch = true`.
- `/cuidemo` dice que no tienes acceso: `add_ace group.admin concept_ui.edit allow` y estar en ese grupo, o `Config.Demo.permission = false`.
- Los iconos salen como cuadrados: Font Awesome carga desde jsDelivr. Si está bloqueado, `Config.FontAwesome = false`.
- Cambié `config.lua` y no cambia nada: gana el `theme.json` guardado. En la consola del servidor, `editui reset`.
- Un script da `No such export` con concept_ui: arranca antes que concept_ui. Bájalo en `server.cfg`.

## Soporte y licencia

Soporte: [Discord](https://discord.com/invite/HPTZzHHwe6). Más scripts: [store.conceptstudio.store](https://store.conceptstudio.store). Código: MIT. Fuentes: SIL OFL 1.1. Detalles en `THIRD_PARTY_LICENSES.md`.
