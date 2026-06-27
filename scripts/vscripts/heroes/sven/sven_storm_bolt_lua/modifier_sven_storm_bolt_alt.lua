modifier_sven_storm_bolt_alt = modifier_sven_storm_bolt_alt or class({})
function modifier_sven_storm_bolt_alt:IsPurgable() return false end
function modifier_sven_storm_bolt_alt:IsPurgeException() return true end
function modifier_sven_storm_bolt_alt:RemoveOnDeath() return true end
function modifier_sven_storm_bolt_alt:IsHidden() return true end

function modifier_sven_storm_bolt_alt:OnCreated()
    if not IsServer() then return end
end

function modifier_sven_storm_bolt_alt:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION
    }
end

function modifier_sven_storm_bolt_alt:GetOverrideAnimation()
    return ACT_DOTA_OVERRIDE_ABILITY_1
end

function modifier_sven_storm_bolt_alt:CheckState()
    return{
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true
    }
end