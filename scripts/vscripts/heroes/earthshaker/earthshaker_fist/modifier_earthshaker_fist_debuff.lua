modifier_earthshaker_fist_debuff = modifier_earthshaker_fist_debuff or class({})
function modifier_earthshaker_fist_debuff:IsPurgable() return true end
function modifier_earthshaker_fist_debuff:IsPurgeException() return true end
function modifier_earthshaker_fist_debuff:RemoveOnDeath() return true end
function modifier_earthshaker_fist_debuff:IsHidden() return false end

function modifier_earthshaker_fist_debuff:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE 
    }
end

function modifier_earthshaker_fist_debuff:GetModifierMoveSpeedBonus_Percentage()
    return -100
end