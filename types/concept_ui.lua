---@meta concept_ui
-- Type definitions for lua-language-server. Not loaded by the game.
-- Add this folder to "Lua.workspace.library" in your editor settings, then:
--   ---@type ConceptUI
--   local ui = exports.concept_ui
--   ui:Notify({ title = 'Hi', description = 'There', type = 'success' })

---@alias CUINotifyType 'success'|'error'|'warning'|'info'|'primary'|'inform'
---@alias CUINotifyPosition 'top-right'|'top-left'|'top'|'bottom-right'|'bottom-left'|'bottom'|'center-right'|'center-left'|'top-center'|'bottom-center'
---@alias CUIIconAnimation 'spin'|'spinPulse'|'spinReverse'|'pulse'|'beat'|'fade'|'beatFade'|'bounce'|'shake'
---@alias CUIIcon string|{ [1]: string, [2]: string }

---@class CUINotify
---@field title? string
---@field description? string
---@field type? CUINotifyType
---@field duration? integer milliseconds, 1000 - 60000
---@field position? CUINotifyPosition
---@field icon? CUIIcon
---@field iconColor? string hex
---@field iconAnimation? CUIIconAnimation
---@field showDuration? boolean
---@field id? string a later notify with the same id replaces this one

---@class CUITextUIOptions
---@field key? string
---@field keys? { key: string, label: string }[]
---@field position? 'left-center'|'right-center'|'top'|'bottom'|'top-center'|'bottom-center'
---@field color? string hex
---@field icon? CUIIcon
---@field iconColor? string
---@field iconAnimation? CUIIconAnimation

---@class CUIProgress
---@field label? string
---@field duration integer milliseconds
---@field position? 'bottom'|'top'|'middle'
---@field canCancel? boolean
---@field useWhileDead? boolean
---@field allowRagdoll? boolean
---@field allowSwimming? boolean
---@field allowCuffed? boolean
---@field allowFalling? boolean
---@field disable? { move?: boolean, car?: boolean, combat?: boolean, mouse?: boolean }
---@field anim? { dict?: string, clip?: string, flag?: integer, blendIn?: number, blendOut?: number, duration?: integer, playbackRate?: number, scenario?: string, playEnter?: boolean }
---@field prop? CUIProp|CUIProp[]

---@class CUIProp
---@field model string|integer
---@field bone? integer
---@field pos? vector3
---@field rot? vector3
---@field rotOrder? integer

---@class CUIAlert
---@field header? string
---@field content? string **bold**, *italic*, `code` and line breaks
---@field centered? boolean
---@field cancel? boolean
---@field size? 'xs'|'sm'|'md'|'lg'|'xl'
---@field labels? { confirm?: string, cancel?: string }

---@alias CUIInputType 'input'|'number'|'checkbox'|'select'|'slider'|'multi-select'|'date'|'date-range'|'time'|'textarea'|'color'

---@class CUIInputRow
---@field type? CUIInputType
---@field label? string
---@field description? string
---@field placeholder? string
---@field icon? CUIIcon
---@field iconColor? string
---@field default? any
---@field required? boolean
---@field disabled? boolean
---@field password? boolean
---@field checked? boolean
---@field min? number
---@field max? number
---@field step? number
---@field minLength? integer
---@field maxLength? integer
---@field autosize? boolean
---@field options? { value: string|number, label?: string }[]
---@field searchable? boolean
---@field clearable? boolean
---@field maxSelectedValues? integer
---@field returnString? boolean
---@field format? string like 'DD/MM/YYYY'

---@class CUIContextOption
---@field title? string
---@field description? string
---@field icon? CUIIcon
---@field iconColor? string
---@field image? string https:// or nui:// URL
---@field menu? string id of a submenu
---@field arrow? boolean
---@field progress? number
---@field colorScheme? string
---@field metadata? { label?: string, value: any }[]|table<string, any>
---@field disabled? boolean
---@field readOnly? boolean
---@field keepOpen? boolean
---@field onSelect? fun(args: any)
---@field event? string
---@field serverEvent? string
---@field args? any

---@class CUIContext
---@field id string
---@field title? string
---@field menu? string the back button opens this menu
---@field canClose? boolean
---@field onExit? fun()
---@field onBack? fun()
---@field options CUIContextOption[]|table<string, CUIContextOption>

---@class CUIMenuOption
---@field label string
---@field description? string
---@field icon? CUIIcon
---@field iconColor? string
---@field values? (string|{ label: string, description?: string })[]
---@field defaultIndex? integer
---@field checked? boolean
---@field progress? number
---@field colorScheme? string
---@field close? boolean false keeps the menu open on Enter
---@field args? table

---@class CUIMenu
---@field id string
---@field title string
---@field options CUIMenuOption[]
---@field position? 'top-left'|'top-right'|'bottom-left'|'bottom-right'
---@field canClose? boolean
---@field disableInput? boolean
---@field onClose? fun(keyPressed?: 'Escape'|'Backspace')
---@field onSelected? fun(selected: integer, secondary: integer|boolean|nil, args: table)
---@field onSideScroll? fun(selected: integer, scrollIndex: integer, args: any)
---@field onCheck? fun(selected: integer, checked: boolean, args: any)

---@class CUIRadialItem
---@field id? string needed in the global ring
---@field label string
---@field icon? CUIIcon
---@field iconColor? string
---@field menu? string id of a radial submenu
---@field keepOpen? boolean
---@field onSelect? fun(currentMenu: string|nil, itemIndex: integer)|string a function or an export name of your resource

---@class CUITheme
---@field preset? 'default'|'midnight'|'light'
---@field accent? string hex
---@field background? string hex
---@field opacity? number 0.3 - 1
---@field radius? number 0 - 20
---@field scale? number 0.6 - 2

---@class ConceptUI
local ConceptUI = {}

---@param data CUINotify|string
---@param b? string
---@param c? string|integer
---@param d? integer
---@return string|nil id
function ConceptUI:Notify(data, b, c, d) end

---@param text string
---@param options? CUITextUIOptions
function ConceptUI:ShowTextUI(text, options) end
function ConceptUI:HideTextUI() end
---@return boolean open, string|nil text
function ConceptUI:IsTextUIOpen() end

---@param data CUIProgress
---@return boolean finished
function ConceptUI:Progress(data) end
---@param data CUIProgress
---@return boolean finished
function ConceptUI:ProgressCircle(data) end
---@return boolean
function ConceptUI:IsProgressActive() end
function ConceptUI:CancelProgress() end

---@param data CUIAlert
---@param timeout? integer milliseconds
---@return 'confirm'|'cancel'|nil
function ConceptUI:Alert(data, timeout) end
function ConceptUI:CloseAlert() end

---@param heading string
---@param rows (CUIInputRow|string)[]
---@param options? { allowCancel?: boolean, size?: 'xs'|'sm'|'md'|'lg'|'xl' }
---@return any[]|nil values
function ConceptUI:InputDialog(heading, rows, options) end
function ConceptUI:CloseInputDialog() end
---@return boolean
function ConceptUI:IsInputDialogOpen() end

---@param menu CUIContext|CUIContext[]
---@param owner? string
function ConceptUI:RegisterContext(menu, owner) end
---@param id string
function ConceptUI:ShowContext(id) end
---@param runOnExit? boolean
function ConceptUI:HideContext(runOnExit) end
---@return string|nil
function ConceptUI:GetOpenContextMenu() end

---@param menu CUIMenu
---@param cb? fun(selected: integer, scrollIndex?: integer, args?: any, checked?: boolean)
---@param owner? string
function ConceptUI:RegisterMenu(menu, cb, owner) end
---@param id string
---@param startIndex? integer
function ConceptUI:ShowMenu(id, startIndex) end
---@param runOnClose? boolean
function ConceptUI:HideMenu(runOnClose) end
---@param id string
---@param options CUIMenuOption|CUIMenuOption[]
---@param index? integer
function ConceptUI:SetMenuOptions(id, options, index) end
---@return string|nil
function ConceptUI:GetOpenMenu() end

---@param items CUIRadialItem|CUIRadialItem[]
---@param parentId? string
---@param owner? string
function ConceptUI:AddRadialItem(items, parentId, owner) end
---@param id string
---@param parentId? string
function ConceptUI:RemoveRadialItem(id, parentId) end
function ConceptUI:ClearRadialItems() end
---@param radial { id: string, items: CUIRadialItem[] }
---@param owner? string
function ConceptUI:RegisterRadial(radial, owner) end
function ConceptUI:HideRadial() end
---@param state boolean
function ConceptUI:DisableRadial(state) end
---@return string|nil
function ConceptUI:GetCurrentRadialId() end
---@return boolean
function ConceptUI:IsRadialOpen() end

---@param difficulty 'easy'|'medium'|'hard'|{ areaSize: number, speedMultiplier: number }|('easy'|'medium'|'hard'|{ areaSize: number, speedMultiplier: number })[]
---@param inputs? string[]
---@return boolean
function ConceptUI:SkillCheck(difficulty, inputs) end
---@return boolean
function ConceptUI:SkillCheckActive() end
function ConceptUI:CancelSkillCheck() end

---@param message { args?: string[], color?: integer[], template?: string, multiline?: boolean }
function ConceptUI:AddChatMessage(message) end
function ConceptUI:ClearChat() end
---@return boolean
function ConceptUI:IsChatOpen() end
function ConceptUI:CloseChat() end
---@param mode 'fade'|'always'|'hidden'
---@param save? boolean
---@return boolean
function ConceptUI:SetChatMode(mode, save) end
---@return 'fade'|'always'|'hidden'
function ConceptUI:GetChatMode() end

---@param changes table<string, string|false>
function ConceptUI:SetLayout(changes) end
---@return table<string, string>
function ConceptUI:GetLayout() end
---@param state boolean
---@param reason? string
function ConceptUI:SetHidden(state, reason) end
---@return boolean
function ConceptUI:IsHidden() end
---@param theme CUITheme|'default'|'midnight'|'light'|nil
function ConceptUI:SetTheme(theme) end
---@return CUITheme
function ConceptUI:GetTheme() end
