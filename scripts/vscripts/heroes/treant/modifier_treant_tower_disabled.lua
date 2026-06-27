modifier_treant_tower_disabled = class({})
function modifier_treant_tower_disabled:IsHidden() return true end
function modifier_treant_tower_disabled:IsPurgable() return false end
function modifier_treant_tower_disabled:IsPurgeException() return false end
function modifier_treant_tower_disabled:RemoveOnDeath() return false end

function modifier_treant_tower_disabled:OnCreated()
    if not IsServer() then return end
    self:GetParent():AddNoDraw()
end

function modifier_treant_tower_disabled:OnDestroy()
    if not IsServer() then return end
    self:GetParent():RemoveNoDraw()
    ResolveNPCPositions(self:GetParent():GetAbsOrigin(), 128)
end

function modifier_treant_tower_disabled:CheckState()
    return
    {
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_DEBUFF_IMMUNE] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_INVISIBLE] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

function modifier_treant_tower_disabled:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_MAGICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PURE,
    }
end

function modifier_treant_tower_disabled:GetAbsoluteNoDamagePhysical()
    return 1
end

function modifier_treant_tower_disabled:GetAbsoluteNoDamageMagical()
    return 1
end

function modifier_treant_tower_disabled:GetAbsoluteNoDamagePure()
    return 1
end