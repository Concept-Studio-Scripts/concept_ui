# chat (for concept_ui)

Optional. Some scripts call FiveM's chat by its name: `exports.chat:addMessage(...)`, `exports.chat:registerMessageHook(...)`. Exports belong to a resource name, so those only work when a resource called `chat` answers them. This folder is that resource: it passes every call to concept_ui.

You only need it when a script on your server uses `exports.chat`. `dependency 'chat'` works without it, because concept_ui declares `provide 'chat'`.

1. Remove or rename FiveM's own `chat` folder (in `resources/[gameplay]` of the default server data), so this one is the only `chat`.
2. Copy this `chat` folder into your `resources`.
3. In `server.cfg`: `ensure concept_ui`, then `ensure chat`.

concept_ui sees the `concept_ui_shim 'yes'` line in this manifest and knows it is not FiveM's chat, so its own chat stays on.
