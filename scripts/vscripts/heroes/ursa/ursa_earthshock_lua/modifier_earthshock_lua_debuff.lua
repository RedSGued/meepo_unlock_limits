modifier_earthshock_lua_debuff = modifier_earthshock_lua_debuff or class({})
function modifier_earthshock_lua_debuff:IsPurgable() return true end
function modifier_earthshock_lua_debuff:IsPurgeException() return true end
function modifier_earthshock_lua_debuff:RemoveOnDeath() return true end
function modifier_earthshock_lua_debuff:IsHidden() return false end

function modifier_earthshock_lua_debuff:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_earthshock_lua_debuff:GetModifierMoveSpeedBonus_Percentage()
    return self:GetAbility():GetSpecialValueFor("movement_slow")
end