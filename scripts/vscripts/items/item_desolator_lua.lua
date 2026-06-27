item_desolator_lua = class({})

function item_desolator_lua:GetIntrinsicModifierName()
    return "modifier_item_desolator_lua"
end

modifier_item_desolator_lua = class({})

LinkLuaModifier("modifier_item_desolator_lua", "items/item_desolator_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_desolator_curruption_lua", "items/item_desolator_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_desolator_lua:IsHidden()
    return true
end

function modifier_item_desolator_lua:IsDebuff()
    return false
end

function modifier_item_desolator_lua:IsPurgable()
    return false
end

function modifier_item_desolator_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_desolator_lua:IsStunDebuff()
    return false
end

function modifier_item_desolator_lua:RemoveOnDeath()
    return false
end

function modifier_item_desolator_lua:DestroyOnExpire()
    return false
end

function modifier_item_desolator_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_desolator_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_PROJECTILE_NAME,
    }
end

function modifier_item_desolator_lua:GetModifierProjectileName()
    return "particles/items_fx/desolator_projectile.vpcf"
end

function modifier_item_desolator_lua:GetModifierPreAttack_BonusDamage()
    return self:GetAbility():GetSpecialValueFor("bonus_damage") + self:GetAbility():GetCurrentAbilityCharges()
end

function modifier_item_desolator_lua:CustomOnAttackLanded(data)
    if data.attacker == self:GetParent() then
        local mod
        local apply = true
        local mod_s = data.target:FindAllModifiersByName("modifier_item_desolator_curruption_lua")
        for _,v in pairs(mod_s) do
            if v:GetAbility() == self:GetAbility() then
                apply = false
                mod = v
                break
            end
        end
        if apply then
            data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_desolator_curruption_lua", {duration = self:GetAbility():GetSpecialValueFor("corruption_duration")})
        else
            mod:SetDuration(self:GetAbility():GetSpecialValueFor("corruption_duration"), true)
        end
    end
end

modifier_item_desolator_curruption_lua = class({})
--Classifications template
function modifier_item_desolator_curruption_lua:IsHidden()
    return false
end

function modifier_item_desolator_curruption_lua:IsDebuff()
    return true
end

function modifier_item_desolator_curruption_lua:IsPurgable()
    return true
end

function modifier_item_desolator_curruption_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_desolator_curruption_lua:IsStunDebuff()
    return false
end

function modifier_item_desolator_curruption_lua:RemoveOnDeath()
    return true
end

function modifier_item_desolator_curruption_lua:DestroyOnExpire()
    return true
end

function modifier_item_desolator_curruption_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_desolator_curruption_lua:OnDestroy()
    if IsServer() then
        if self:GetParent():IsRealHero() and not self:GetParent():IsAlive() then
            self:GetAbility():SetCurrentCharges(self:GetAbility():GetCurrentAbilityCharges() + 2)
        end
    end
end

function modifier_item_desolator_curruption_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_item_desolator_curruption_lua:GetModifierPhysicalArmorBonus()
    return self:GetAbility():GetSpecialValueFor("corruption_armor")
end