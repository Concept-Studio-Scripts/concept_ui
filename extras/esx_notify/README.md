# esx_notify for concept_ui

A stand-in for ESX's own `esx_notify`. es_extended sends every notification to a resource with this name, so with this one in place they show in concept_ui and es_extended stays untouched (updates don't undo it).

1. Move the stock `esx_notify` folder out of `resources` (keep it somewhere).
2. Copy this folder in its place.
3. Make sure `concept_ui` starts before `es_extended` in server.cfg, then restart the server.

Use this instead of `cui_framework install` on ESX. With this in place `cui_framework status` says ESX is covered.
