-- exports.chat:addMessage / registerMessageHook / registerMode / unregisterMode, answered by concept_ui.
-- Hooks and modes belong to the resource that called, so they go away when it stops.
exports('addMessage', function(...) return exports.concept_ui:addMessage(...) end)
exports('registerMessageHook', function(fn) return exports.concept_ui:registerMessageHook(fn, GetInvokingResource()) end)
exports('registerMode', function(data) return exports.concept_ui:registerMode(data, GetInvokingResource()) end)
exports('unregisterMode', function(name) return exports.concept_ui:unregisterMode(name) end)
