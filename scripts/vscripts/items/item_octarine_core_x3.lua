
item_octarine_core_x3 = class({})

function item_octarine_core_x3:GetIntrinsicModifierName()
    return "modifier_item_octarine_core_x3"
end

function item_octarine_core_x3:OnSpellStart()
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_item_octarine_core_x3_active", {duration = self:GetSpecialValueFor("active_duration")})
end

function item_octarine_core_x3:IsRefreshable()
	return false
end

function item_octarine_core_x3:GetCooldown(iLevel)
	return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
end

modifier_item_octarine_core_x3 = class({})

LinkLuaModifier("modifier_item_octarine_core_x3", "items/item_octarine_core_x3.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_octarine_core_x3_active", "items/item_octarine_core_x3.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_octarine_core_x3:IsHidden()
    return true
end

function modifier_item_octarine_core_x3:IsDebuff()
    return false
end

function modifier_item_octarine_core_x3:IsPurgable()
    return false
end

function modifier_item_octarine_core_x3:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_octarine_core_x3:IsStunDebuff()
    return false
end

function modifier_item_octarine_core_x3:RemoveOnDeath()
    return false
end

function modifier_item_octarine_core_x3:DestroyOnExpire()
    return false
end

function modifier_item_octarine_core_x3:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE
    }
end

function modifier_item_octarine_core_x3:GetModifierConstantManaRegen()
    return self:GetAbility():GetSpecialValueFor("bonus_mana_regen")
end

function modifier_item_octarine_core_x3:GetModifierHealthBonus()
    return self:GetAbility():GetSpecialValueFor("bonus_health")
end

function modifier_item_octarine_core_x3:GetModifierPercentageCooldown()
    return self:GetAbility():GetSpecialValueFor("bonus_cooldown")
end

function modifier_item_octarine_core_x3:GetModifierManaBonus()
    return self:GetAbility():GetSpecialValueFor("bonus_mana")
end

modifier_item_octarine_core_x3_active = class({})
function modifier_item_octarine_core_x3_active:IsHidden() return false end
function modifier_item_octarine_core_x3_active:IsDebuff() return false end
function modifier_item_octarine_core_x3_active:IsPurgable() return false end
function modifier_item_octarine_core_x3_active:IsPurgeException() return false end
function modifier_item_octarine_core_x3_active:IsStunDebuff() return false end
function modifier_item_octarine_core_x3_active:RemoveOnDeath() return true end
function modifier_item_octarine_core_x3_active:DestroyOnExpire() return true end

function modifier_item_octarine_core_x3_active:OnCreated()
    self.active_fixed_cd = self:GetAbility():GetSpecialValueFor("active_fixed_cd")
    if not IsServer() then return end
    -- local caster = self:GetCaster()
    -- for i=0,8 do
    --     local abi = caster:GetAbilityByIndex(i)
    --     if abi and abi:GetCooldownTimeRemaining() > self.active_fixed_cd then
    --         abi:EndCooldown()
    --         abi:StartCooldown(2)
    --     end
    -- end
end

function modifier_item_octarine_core_x3_active:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
        MODIFIER_PROPERTY_TOOLTIP
    }
end

function modifier_item_octarine_core_x3_active:OnTooltip() 
    return self.active_fixed_cd
end

function modifier_item_octarine_core_x3_active:CustomOnAbilityFullyCast(data)
    if data.unit == self:GetParent() then
        if data.ability and data.ability:IsItem() then
			return
		end
        if data.ability:GetCooldown(data.ability:GetLevel()) > self.active_fixed_cd then
            data.ability:EndCooldown()
            data.ability:StartCooldown(self.active_fixed_cd)
        end
    end
end