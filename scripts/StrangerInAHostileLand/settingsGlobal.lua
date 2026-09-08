---@diagnostic disable: missing-fields
---@omw-context global
local I = require("openmw.interfaces")

I.Settings.registerGroup {
    key = 'SettingsStrangerInAHostileLand',
    page = 'StrangerInAHostileLand',
    l10n = 'StrangerInAHostileLand',
    name = 'settings_groupName',
    permanentStorage = true,
    order = 1,
    settings = {
        {
            key = 'multiplier',
            name = 'multiplier_name',
            description = 'multiplier_desc',
            renderer = 'number',
            default = 1,
        },
        {
            key = 'log',
            name = 'log_name',
            renderer = 'checkbox',
            default = false,
        },
    }
}
