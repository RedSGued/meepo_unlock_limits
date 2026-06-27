LinkLuaModifier( "modifier_antimage_counterspell_lua", "heroes/antimage/antimage_counterspell_lua.lua", LUA_MODIFIER_MOTION_NONE )

antimage_counterspell_lua = class({})

function antimage_counterspell_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "antimage_counterspell_30lvl"
	end
	return "antimage_counterspell"
end

function antimage_counterspell_lua:OnUpgrade()
	if self:bIsUpgraded() then
		local mod = self:GetCaster():FindModifierByName("modifier_antimage_counterspell_lua")
		if mod then
			mod:StartIntervalThink(FrameTime())
		end
	end
end

function antimage_counterspell_lua:OnAbilityUpgrade(hUpgradeAbility)
	if not self.antimage_mana_void_30lvl and hUpgradeAbility:GetAbilityName() == "antimage_mana_void" and hUpgradeAbility:bIsUpgraded() then
		self.antimage_mana_void_30lvl = true
		local abi = self:GetCaster():FindAbilityByName("antimage_explode")
		if abi then
			abi:SetLevel(1)
			abi:SetHidden(false)
		end
	end
end

function antimage_counterspell_lua:OnSpellStart()
	EmitSoundOn("Hero_Antimage.Counterspell.Cast", self:GetCaster())
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_antimage_counterspell", {duration = self:GetSpecialValueFor("duration")})
end

function antimage_counterspell_lua:GetIntrinsicModifierName()
	return "modifier_antimage_counterspell_lua"
end

modifier_antimage_counterspell_lua = class({})
function modifier_antimage_counterspell_lua:IsHidden() return true end
function modifier_antimage_counterspell_lua:IsDebuff() return false end
function modifier_antimage_counterspell_lua:IsPurgable() return false end
function modifier_antimage_counterspell_lua:IsPurgeException() return false end
function modifier_antimage_counterspell_lua:IsStunDebuff() return false end
function modifier_antimage_counterspell_lua:RemoveOnDeath() return false end
function modifier_antimage_counterspell_lua:DestroyOnExpire() return false end

function modifier_antimage_counterspell_lua:OnCreated()
	self.magic_resistance = self:GetAbility():GetSpecialValueFor("magic_resistance")
end

function modifier_antimage_counterspell_lua:OnRefresh()
	self.magic_resistance = self:GetAbility():GetSpecialValueFor("magic_resistance")
end

function modifier_antimage_counterspell_lua:OnIntervalThink()
	if self:GetParent():IsAlive() then
		self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_antimage_counterspell", {duration = -1})
		-- self.modifier = self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_antimage_counterspell", {})
	end
end

function modifier_antimage_counterspell_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		-- MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
end

function modifier_antimage_counterspell_lua:GetModifierMagicalResistanceBonus()
	return self.magic_resistance
end

-- function modifier_antimage_counterspell_lua:OnAbilityFullyCast(data)
-- 	if self.modifier and data.target and data.target == self:GetParent() then
-- 		self:GetAbility():UseResources(false, false, false, true)
-- 		self.modifier:Destroy()
-- 		self.modifier = nil
-- 	end
-- end