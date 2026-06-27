modifier_creep_additive = modifier_creep_additive or class({})
function modifier_creep_additive:IsPurgable() return false end
function modifier_creep_additive:IsPurgeException() return false end
function modifier_creep_additive:RemoveOnDeath() return true end
function modifier_creep_additive:IsHidden() return true end

function modifier_creep_additive:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
    }
end

function modifier_creep_additive:GetModifierIncomingDamage_Percentage(event)
    return self:GetAbility():GetSpecialValueFor("additive_damage")
end