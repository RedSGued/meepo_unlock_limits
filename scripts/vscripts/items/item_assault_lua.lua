item_assault_lua = class({})

function item_assault_lua:GetIntrinsicModifierName()
	return "modifier_item_assault_lua"
end

modifier_item_assault_lua = class({})

LinkLuaModifier("modifier_item_assault_lua", "items/item_assault_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_assault_positive_lua", "items/item_assault_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_assault_positive_aura_lua", "items/item_assault_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_assault_negative_armor_lua", "items/item_assault_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_assault_negative_armor_aura_lua", "items/item_assault_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_assault_lua:IsHidden()
	return true
end

function modifier_item_assault_lua:IsDebuff()
	return false
end

function modifier_item_assault_lua:IsPurgable()
	return false
end

function modifier_item_assault_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_assault_lua:IsStunDebuff()
	return false
end

function modifier_item_assault_lua:RemoveOnDeath()
	return false
end

function modifier_item_assault_lua:DestroyOnExpire()
	return false
end

function modifier_item_assault_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_assault_lua:OnCreated()
	if not IsServer() then
		return
	end
	self.modifier_item_assault_positive_lua = self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_item_assault_positive_lua", {})
	self.modifier_item_assault_negative_armor_lua = self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_item_assault_negative_armor_lua", {})
end

function modifier_item_assault_lua:OnDestroy()
	if not IsServer() then
		return
	end
	self.modifier_item_assault_positive_lua:Destroy()
	self.modifier_item_assault_negative_armor_lua:Destroy()
end

function modifier_item_assault_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

function modifier_item_assault_lua:GetModifierPhysicalArmorBonus()
	return self:GetAbility():GetSpecialValueFor("bonus_armor")
end

function modifier_item_assault_lua:GetModifierAttackSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
end

modifier_item_assault_positive_lua = class({})
--Classifications template
function modifier_item_assault_positive_lua:IsHidden()
	return true
end

function modifier_item_assault_positive_lua:IsDebuff()
	return false
end

function modifier_item_assault_positive_lua:IsPurgable()
	return false
end

function modifier_item_assault_positive_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_assault_positive_lua:IsStunDebuff()
	return false
end

function modifier_item_assault_positive_lua:RemoveOnDeath()
	return false
end

function modifier_item_assault_positive_lua:DestroyOnExpire()
	return false
end

function modifier_item_assault_positive_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_item_assault_positive_lua:IsAura()
	return not self:GetParent():IsIllusion()
end

function modifier_item_assault_positive_lua:GetModifierAura()
	return "modifier_item_assault_positive_aura_lua"
end

function modifier_item_assault_positive_lua:GetAuraRadius()
	return self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_item_assault_positive_lua:GetAuraDuration()
	return 0.5
end

function modifier_item_assault_positive_lua:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_item_assault_positive_lua:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_BUILDING
end

function modifier_item_assault_positive_lua:GetAuraSearchFlags()
	return 0
end

modifier_item_assault_positive_aura_lua = class({})
--Classifications template
function modifier_item_assault_positive_aura_lua:IsHidden()
	return false
end

function modifier_item_assault_positive_aura_lua:IsDebuff()
	return false
end

function modifier_item_assault_positive_aura_lua:IsPurgable()
	return false
end

function modifier_item_assault_positive_aura_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_assault_positive_aura_lua:IsStunDebuff()
	return false
end

function modifier_item_assault_positive_aura_lua:RemoveOnDeath()
	return true
end

function modifier_item_assault_positive_aura_lua:DestroyOnExpire()
	return true
end

function modifier_item_assault_positive_aura_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_assault_positive_aura_lua:OnCreated()
    if not IsServer() then
        return
    end
    self:OnIntervalThink()
    self:StartIntervalThink(FrameTime())
end

function modifier_item_assault_positive_aura_lua:OnIntervalThink()
    local c = self:GetCaster():GetCountItemsInInventoryAndBackpack(self:GetAbility())
    if c > 1 then
        self:SetStackCount(c)
    else
        self:SetStackCount(0)
    end
end

function modifier_item_assault_positive_aura_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

function modifier_item_assault_positive_aura_lua:GetModifierPhysicalArmorBonus()
	return self:GetAbility():GetSpecialValueFor("aura_positive_armor") * math.max(self:GetStackCount(), 1)
end

function modifier_item_assault_positive_aura_lua:GetModifierAttackSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("aura_attack_speed") * math.max(self:GetStackCount(), 1)
end

modifier_item_assault_negative_armor_lua = class({})
--Classifications template
function modifier_item_assault_negative_armor_lua:IsHidden()
	return true
end

function modifier_item_assault_negative_armor_lua:IsDebuff()
	return false
end

function modifier_item_assault_negative_armor_lua:IsPurgable()
	return false
end

function modifier_item_assault_negative_armor_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_assault_negative_armor_lua:IsStunDebuff()
	return false
end

function modifier_item_assault_negative_armor_lua:RemoveOnDeath()
	return false
end

function modifier_item_assault_negative_armor_lua:DestroyOnExpire()
	return false
end

function modifier_item_assault_negative_armor_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_item_assault_negative_armor_lua:IsAura()
	return not self:GetParent():IsIllusion()
end

function modifier_item_assault_negative_armor_lua:GetModifierAura()
	return "modifier_item_assault_negative_armor_aura_lua"
end

function modifier_item_assault_negative_armor_lua:GetAuraRadius()
	return self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_item_assault_negative_armor_lua:GetAuraDuration()
	return 0.5
end

function modifier_item_assault_negative_armor_lua:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_item_assault_negative_armor_lua:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_BUILDING
end

function modifier_item_assault_negative_armor_lua:GetAuraSearchFlags()
	return 0
end

modifier_item_assault_negative_armor_aura_lua = class({})
--Classifications template
function modifier_item_assault_negative_armor_aura_lua:IsHidden()
	return false
end

function modifier_item_assault_negative_armor_aura_lua:IsDebuff()
	return true
end

function modifier_item_assault_negative_armor_aura_lua:IsPurgable()
	return false
end

function modifier_item_assault_negative_armor_aura_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_assault_negative_armor_aura_lua:IsStunDebuff()
	return false
end

function modifier_item_assault_negative_armor_aura_lua:RemoveOnDeath()
	return true
end

function modifier_item_assault_negative_armor_aura_lua:DestroyOnExpire()
	return true
end

function modifier_item_assault_negative_armor_aura_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_assault_negative_armor_aura_lua:OnCreated()
    if not IsServer() then
        return
    end
    self:OnIntervalThink()
    self:StartIntervalThink(FrameTime())
end

function modifier_item_assault_negative_armor_aura_lua:OnIntervalThink()
    local c = self:GetCaster():GetCountItemsInInventoryAndBackpack(self:GetAbility())
    if c > 1 then
        self:SetStackCount(c)
    else
        self:SetStackCount(0)
    end
end

function modifier_item_assault_negative_armor_aura_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
	}
end

function modifier_item_assault_negative_armor_aura_lua:GetModifierPhysicalArmorBonus()
	return self:GetAbility():GetSpecialValueFor("aura_negative_armor") * math.max(self:GetStackCount(), 1)
end