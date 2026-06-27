modifier_minimap_dummy = class({})
function modifier_minimap_dummy:IsPurgable() return false end
function modifier_minimap_dummy:IsPurgeException() return false end
function modifier_minimap_dummy:IsHidden() return true end

function modifier_minimap_dummy:OnCreated(params)
    if not IsServer() then return end
    self.index = EntIndexToHScript(params.index)
    self:StartIntervalThink(0.5)
end

function modifier_minimap_dummy:OnIntervalThink()
    if not IsServer() then return end
    if self.index and self.index:IsNull() then
        self:Destroy()
    end
end

function modifier_minimap_dummy:OnDestroy()
    if not IsServer() then return end
    UTIL_Remove(self:GetParent())
end

function modifier_minimap_dummy:CheckState()
    return
    {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_PROVIDES_VISION] = true,
        [MODIFIER_STATE_UNTARGETABLE] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
    }
end

function modifier_minimap_dummy:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_PROVIDES_FOW_POSITION
    }
end

function modifier_minimap_dummy:GetModifierProvidesFOWVision()
    return 1
end