---@omw-context player
local self = require("openmw.self")
local core = require("openmw.core")

if self.type.isCharGenFinished(self) then
    core.sendGlobalEvent("StraingerInAHostileLand_registerPlayer", self)
    return
end

local chargenFinished = false

return {
    engineHandlers = {
        onUpdate = function()
            if not chargenFinished and self.type.isCharGenFinished(self) then
                chargenFinished = true
                core.sendGlobalEvent("StraingerInAHostileLand_registerPlayer", self)
            end
        end
    }
}