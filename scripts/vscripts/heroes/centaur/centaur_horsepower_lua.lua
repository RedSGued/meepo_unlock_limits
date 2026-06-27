LinkLuaModifier("modifier_centaur_horsepower_lua", "heroes/centaur/centaur_horsepower_lua", 0)

centaur_horsepower_lua = centaur_horsepower_lua or class({})

function centaur_horsepower_lua:GetIntrinsicModifierName()
    return "modifier_centaur_horsepower_lua"
end

modifier_centaur_horsepower_lua = modifier_centaur_horsepower_lua or class({})
function modifier_centaur_horsepower_lua:IsPurgable() return false end
function modifier_centaur_horsepower_lua:IsPurgeException() return false end
function modifier_centaur_horsepower_lua:RemoveOnDeath() return false end
function modifier_centaur_horsepower_lua:IsHidden() return true end

function modifier_centaur_horsepower_lua:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT 
    }
end

function modifier_centaur_horsepower_lua:GetModifierMoveSpeedBonus_Constant()
    return self:GetParent():GetStrength() * self:GetAbility():GetSpecialValueFor("strength_to_movement_pct") / 100
end