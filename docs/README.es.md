# Concept UI

Un paquete de UI gratuito para FiveM de Concept Studio. Notificaciones, avisos de interacción, barras de progreso, diálogos, menús y pruebas de habilidad con un estilo plano de juego, con tres temas y un editor dentro del juego. Las llamadas aceptan las mismas opciones que ox_lib, así que cambiar suele ser solo renombrar, y `cui_oxlib install` pasa todos los scripts de ox_lib sin editarlos.

![Concept UI: notificaciones, menú contextual, diálogo de entrada y menú radial](images/preview.jpg)

[English](../README.md) · [Magyar](README.hu.md) · [Deutsch](README.de.md) · Español · [Français](README.fr.md) · [Italiano](README.it.md) · [Polski](README.pl.md) · [Português](README.pt.md)

## Qué incluye

- Notificaciones con contador (`x2`), aviso de interacción con varias teclas, barra y círculo de progreso
- Diálogos de alerta y de entrada, menús contextuales con submenús, menús de lista con teclado, menú radial y pruebas de habilidad
- Tres temas (default, midnight, light), cualquier color principal y `/editui` para cambiar el aspecto en el juego, para ti o para todo el servidor
- Traspaso para scripts que no puedes editar: notificaciones de ox_lib, QBCore y ESX, y un ojo de ox_target con el mismo estilo
- Se adapta a la resolución, el texto se lee sobre cualquier color, ocho idiomas, sonidos de interfaz y soporte de mando
- `/cuidemo` muestra cada parte una vez, `/cstest` lo prueba todo en el juego

El chat es un recurso gratuito aparte: [concept_chat](https://github.com/Concept-Studio-Scripts/concept_chat).

## Requisitos

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 o superior (gratis). Necesita ox_lib, oxmysql, OneSync y artifacts del servidor 6116 o superiores.
- El framework es opcional: ox_core, Qbox, QBCore y ESX se detectan a través del bridge.

## Instalación

1. Instala concept_bridge.
2. Pon la carpeta `concept_ui` en `resources` (sin cambiar el nombre) y añádela a `server.cfg` después del bridge y antes de los scripts que la usan:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # tu framework e inventario aquí
   ensure concept_bridge
   ensure concept_ui
   add_ace group.admin concept_ui.edit allow
   ```

3. Ejecuta una vez `cui_oxlib install` en la consola del servidor y reinicia, para que los scripts de ox_lib también usen esta UI.
4. Entra y escribe `/cuidemo`.

## Usarlo en un script

```lua
exports.concept_ui:Notify({ title = 'Payment received', description = 'You were paid $1,250.', type = 'success' })

if exports.concept_ui:Progress({ label = 'Picking the lock', duration = 5000, canCancel = true }) then
    exports.concept_ui:ShowTextUI('Open the door', { key = 'E' })
end
```

Cada parte con ejemplos (en inglés): [COMPONENTS.md](COMPONENTS.md).

## Comandos

| Comando | Quién | Qué hace |
| --- | --- | --- |
| `/editui` | jugadores, admins | El editor de temas. Guardar para mí, o para todos con `concept_ui.edit` |
| `/cuidemo` | `concept_ui.edit` | Muestra cada parte una vez |
| `/cstest` | `concept_ui.edit` | Lo prueba todo en el juego y escribe un informe |
| `cui_oxlib install` / `status` / `remove` | consola del servidor | La UI de cada script de ox_lib viene aquí |
| `cui_framework install` / `status` / `uninstall` | consola del servidor | Lo mismo para las notificaciones de QBCore y ESX |
| `editui reset` | consola del servidor | Vuelve al aspecto de `config.lua` |

## Documentación

La descripción detallada está en inglés: [Partes](COMPONENTS.md) · [Temas](THEMES.md) · [Cambio](SWITCHING.md) · [Configuración](CONFIG.md) · [Solución de problemas](TROUBLESHOOTING.md) · [API](API.md).

## Soporte

Hecho por Concept Studio. Más scripts: [store.conceptstudio.store](https://store.conceptstudio.store). Preguntas y novedades: [Discord](https://discord.com/invite/HPTZzHHwe6).

## Licencia

Gratis y de código abierto, MIT (ver `LICENSE`). Fuentes: SIL OFL 1.1, detalles en `THIRD_PARTY_LICENSES.md`.
