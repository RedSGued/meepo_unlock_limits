item_aether_lens_lua = class({})

function item_aether_lens_lua:GetIntrinsicModifierName()
    return "modifier_item_aether_lens_lua"
end

modifier_item_aether_lens_lua = class({})

LinkLuaModifier("modifier_item_aether_lens_lua", "items/item_aether_lens_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_aether_lens_lua:IsHidden()
    return true
end

function modifier_item_aether_lens_lua:IsDebuff()
    return false
end

function modifier_item_aether_lens_lua:IsPurgable()
    return false
end

function modifier_item_aether_lens_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_aether_lens_lua:IsStunDebuff()
    return false
end

function modifier_item_aether_lens_lua:RemoveOnDeath()
    return false
end

function modifier_item_aether_lens_lua:DestroyOnExpire()
    return false
end

function modifier_item_aether_lens_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_aether_lens_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_CAST_RANGE_BONUS_STACKING,
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
    }
end

function modifier_item_aether_lens_lua:GetModifierCastRangeBonusStacking()
    return self:GetAbility():GetSpecialValueFor("cast_range_bonus")
end

function modifier_item_aether_lens_lua:GetModifierManaBonus()
    return self:GetAbility():GetSpecialValueFor("bonus_mana")
end

function modifier_item_aether_lens_lua:GetModifierConstantManaRegen()
    return self:GetAbility():GetSpecialValueFor("bonus_mana_regen")
end