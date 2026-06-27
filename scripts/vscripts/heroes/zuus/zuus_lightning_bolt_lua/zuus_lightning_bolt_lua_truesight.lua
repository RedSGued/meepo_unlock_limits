zuus_lightning_bolt_lua_truesight = zuus_lightning_bolt_lua_truesight or class({})
function zuus_lightning_bolt_lua_truesight:IsPurgable() return false end
function zuus_lightning_bolt_lua_truesight:IsPurgeException() return false end
function zuus_lightning_bolt_lua_truesight:RemoveOnDeath() return true end
function zuus_lightning_bolt_lua_truesight:IsHidden() return true end

function zuus_lightning_bolt_lua_truesight:OnCreated()
    if not IsServer() then return end
    AddFOWViewer(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), self:GetAbility():GetSpecialValueFor("sight_radius_day"), self:GetDuration(), false)
end

function zuus_lightning_bolt_lua_truesight:CheckState()
    return{
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true
    }
end

function zuus_lightning_bolt_lua_truesight:IsAura()
    return true
end

function zuus_lightning_bolt_lua_truesight:GetAuraDuration()
    return FrameTime()
end

function zuus_lightning_bolt_lua_truesight:GetAuraRadius()
    return self:GetAbility():GetSpecialValueFor("true_sight_radius")
end

function zuus_lightning_bolt_lua_truesight:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
end

function zuus_lightning_bolt_lua_truesight:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function zuus_lightning_bolt_lua_truesight:GetAuraSearchType()
    return DOTA_UNIT_TARGET_ALL 
end

function zuus_lightning_bolt_lua_truesight:GetModifierAura()
    return "modifier_truesight"
end

function zuus_lightning_bolt_lua_truesight:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return end
    UTIL_Remove(parent)
end