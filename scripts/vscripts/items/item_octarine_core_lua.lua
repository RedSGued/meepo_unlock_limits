item_octarine_core_lua = class({})

function item_octarine_core_lua:GetIntrinsicModifierName()
    return "modifier_item_octarine_core_lua"
end

modifier_item_octarine_core_lua = class({})

LinkLuaModifier("modifier_item_octarine_core_lua", "items/item_octarine_core_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_octarine_core_lua:IsHidden()
    return true
end

function modifier_item_octarine_core_lua:IsDebuff()
    return false
end

function modifier_item_octarine_core_lua:IsPurgable()
    return false
end

function modifier_item_octarine_core_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_octarine_core_lua:IsStunDebuff()
    return false
end

function modifier_item_octarine_core_lua:RemoveOnDeath()
    return false
end

function modifier_item_octarine_core_lua:DestroyOnExpire()
    return false
end

function modifier_item_octarine_core_lua:OnCreated()
    self.bonus_mana_regen = self:GetAbility():GetSpecialValueFor("bonus_mana_regen")
    self.bonus_health = self:GetAbility():GetSpecialValueFor("bonus_health")
    self.bonus_cooldown = self:GetAbility():GetSpecialValueFor("bonus_cooldown")
    self.bonus_mana = self:GetAbility():GetSpecialValueFor("bonus_mana")
    self.cooldown_multiplier = 1 - self.bonus_cooldown / 100
    self.parent = self:GetParent()
    if not IsServer() then return end
    self:StartIntervalThink(1)
end

function modifier_item_octarine_core_lua:OnIntervalThink()
    if self.parent:GetCountItemsInInventoryAndBackpack(_, "item_octarine_core_x3") > 0 then 
        self:SetStackCount(0) 
        return
    end
    local count = self.parent:GetCountItemsInInventoryAndBackpack(self:GetAbility())
    local now = self:GetStackCount()
    self:SetStackCount(count)
    if now ~= count then
        self:GetParent():CalculateStatBonus(true)
    end
end

function modifier_item_octarine_core_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE
    }
end

function modifier_item_octarine_core_lua:GetModifierConstantManaRegen()
    return self.bonus_mana_regen * self:GetStackCount()
end

function modifier_item_octarine_core_lua:GetModifierHealthBonus()
    return self.bonus_health * self:GetStackCount()
end

function modifier_item_octarine_core_lua:GetModifierPercentageCooldown()
    local real_reduction = max(self.cooldown_multiplier ^ self:GetStackCount(), 0.25)
    return (1 - real_reduction) * 100
end

function modifier_item_octarine_core_lua:GetModifierManaBonus()
    return self.bonus_mana * self:GetStackCount()
end
