LinkLuaModifier("modifier_item_greater_cuirass_negative_aura", "items/item_greater_cuirass/modifier_item_greater_cuirass_negative", 0)
LinkLuaModifier("modifier_item_greater_cuirass_positive_aura", "items/item_greater_cuirass/modifier_item_greater_cuirass_positive", 0)

modifier_item_greater_cuirass = modifier_item_greater_cuirass or class({})

function modifier_item_greater_cuirass:IsPurgable() return false end
function modifier_item_greater_cuirass:IsPurgeException() return false end
function modifier_item_greater_cuirass:IsHidden() return true end

function modifier_item_greater_cuirass:OnCreated()
    local ability = self:GetAbility()
    self.bonus_attack_speed = ability:GetSpecialValueFor("bonus_attack_speed")
    self.bonus_armor = ability:GetSpecialValueFor("bonus_armor")
    self.bonus_health_regen = ability:GetSpecialValueFor("bonus_health_regen")
    self.bonus_health = ability:GetSpecialValueFor("bonus_health")
    self.bonus_strength = ability:GetSpecialValueFor("bonus_strength")
    self.health_regen_pct = ability:GetSpecialValueFor("health_regen_pct")
    self.block_chance = ability:GetSpecialValueFor("block_chance")
    self.block_damage_melee = ability:GetSpecialValueFor("block_damage_melee")
    self.block_damage_ranged = ability:GetSpecialValueFor("block_damage_ranged")

    if not IsServer() then return end
    self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_item_greater_cuirass_negative_aura", {})
    self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_item_greater_cuirass_positive_aura", {})
    self:OnIntervalThink()
    self:StartIntervalThink(FrameTime())
end

function modifier_item_greater_cuirass:OnIntervalThink()
    local stacks = 0
    local caster = self:GetCaster()
    stacks = stacks + caster:GetCountItemsInInventoryAndBackpack(nil, "item_greater_cuirass")
    self:SetStackCount(stacks)
end

function modifier_item_greater_cuirass:OnDestroy()
    if not IsServer() then return end
    self:GetParent():RemoveModifierByName("modifier_item_greater_cuirass_negative_aura")
    self:GetParent():RemoveModifierByName("modifier_item_greater_cuirass_positive_aura")
end

function modifier_item_greater_cuirass:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_PHYSICAL_CONSTANT_BLOCK
    }
end

function modifier_item_greater_cuirass:GetModifierAttackSpeedBonus_Constant()
    return self.bonus_attack_speed * self:GetStackCount()
end

function modifier_item_greater_cuirass:GetModifierPhysicalArmorBonus()
    return self.bonus_armor * self:GetStackCount()
end

function modifier_item_greater_cuirass:GetModifierConstantHealthRegen()
    return self.bonus_health_regen * self:GetStackCount()
end

function modifier_item_greater_cuirass:GetModifierHealthBonus()
    return self.bonus_health * self:GetStackCount()
end

function modifier_item_greater_cuirass:GetModifierBonusStats_Strength()
    return self.bonus_strength * self:GetStackCount()
end

function modifier_item_greater_cuirass:GetModifierHealthRegenPercentage()
    return self.health_regen_pct * self:GetStackCount()
end

function modifier_item_greater_cuirass:GetModifierPhysical_ConstantBlock(event)
    if not IsServer() then return end
    local target = event.target
    if not RollPseudoRandomPercentage(self.block_chance, DOTA_PSEUDO_RANDOM_ITEM_CRIMSON_GUARD, self:GetParent()) then return end
    if target and target:IsRangedAttacker() then
        return self.block_damage_melee * self:GetStackCount()
    elseif target then
        return self.block_damage_ranged * self:GetStackCount()
    end
    return 0
end