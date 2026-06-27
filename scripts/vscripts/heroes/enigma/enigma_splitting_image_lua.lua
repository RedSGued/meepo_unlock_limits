enigma_splitting_image_lua = class({})

function enigma_splitting_image_lua:GetIntrinsicModifierName()
	return "modifier_enigma_splitting_image_lua"
end

modifier_enigma_splitting_image_lua = class({})

LinkLuaModifier("modifier_enigma_splitting_image_lua", "heroes/enigma/enigma_splitting_image_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_enigma_splitting_image_lua:IsHidden()
	return true
end

function modifier_enigma_splitting_image_lua:IsDebuff()
	return false
end

function modifier_enigma_splitting_image_lua:IsPurgable()
	return false
end

function modifier_enigma_splitting_image_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_enigma_splitting_image_lua:IsStunDebuff()
	return false
end

function modifier_enigma_splitting_image_lua:RemoveOnDeath()
	return false
end

function modifier_enigma_splitting_image_lua:DestroyOnExpire()
	return false
end

function modifier_enigma_splitting_image_lua:OnCreated()
	if not IsServer() then
		return
	end
	self.main_ability = self:GetParent():FindAbilityByName("enigma_demonic_conversion_lua")
	self.damage_threshold = self:GetAbility():GetSpecialValueFor("damage_threshold")
	self.damage_reset_interval = self:GetAbility():GetSpecialValueFor("damage_reset_interval")
	self.damage = 0
end

function modifier_enigma_splitting_image_lua:OnIntervalThink()
	self.damage = 0
	self:StartIntervalThink(-1)
end

function modifier_enigma_splitting_image_lua:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

function modifier_enigma_splitting_image_lua:CustomOnTakeDamage(data)
	if data.unit == self:GetParent() then
		if self:GetAbility():IsCooldownReady() and self.main_ability:GetLevel() > 0 then
			self.damage = self.damage + data.damage
			self:StartIntervalThink(self.damage_reset_interval)
			if self.damage >= self.damage_threshold then
				self:GetAbility():StartCooldown(0.5)
				self.main_ability:CreateEidolon(self:GetParent():GetOrigin(), 1, false)
				self.damage = 0
			end
		end
	end
end

