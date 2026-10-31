-- exports.chat:addMessage / addSuggestion / removeSuggestion / addTemplate, answered by concept_ui
for _, name in ipairs({ 'addMessage', 'addSuggestion', 'removeSuggestion', 'addTemplate' }) do
    exports(name, function(...)
        return exports.concept_ui[name](exports.concept_ui, ...)
    end)
end
