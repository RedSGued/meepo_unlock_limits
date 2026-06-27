item_radiance_lua = class({})

function item_radiance_lua:GetAbilityTextureName()
	if self:GetToggleState() then
		return "item_radiance"
	else
		return "item_radiance_inactive"
	end
end

function item_radiance_lua:GetIntrinsicModifierName()
	return "modifier_item_radiance_lua"
end

function item_radiance_lua:OnToggle()
	if self:GetToggleState() then
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_item_radiance_aura_lua", {})
	else
		for _, mod in pairs(self:GetCaster():FindAllModifiersByName("modifier_item_radiance_aura_lua")) do
			if mod:GetAbility() == self then
				mod:Destroy()
			end
		end
	end
end

function item_radiance_lua:OnOwnerDied()
	self:ToggleAbility()
end

function item_radiance_lua:GetCastRange()
	return 700
end

modifier_item_radiance_lua = class({})

LinkLuaModifier("modifier_item_radiance_lua", "items/item_radiance_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_radiance_aura_lua", "items/item_radiance_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_radiance_aura_damage_lua", "items/item_radiance_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_radiance_lua:IsHidden()
	return true
end

function modifier_item_radiance_lua:IsDebuff()
	return false
end

function modifier_item_radiance_lua:IsPurgable()
	return false
end

function modifier_item_radiance_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_radiance_lua:IsStunDebuff()
	return false
end

function modifier_item_radiance_lua:RemoveOnDeath()
	return true
end

function modifier_item_radiance_lua:DestroyOnExpire()
	return false
end

function modifier_item_radiance_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_radiance_lua:OnCreated()
	if not IsServer() then
		return
	end
	if not self:GetAbility():GetToggleState() then
		self:GetAbility():ToggleAbility()
	end
	self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_radiance_aura_lua", {})
	local pcf = ParticleManager:CreateParticle("particles/items2_fx/radiance_owner.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	self:AddParticle(pcf, false, false, -1, false, false)
end

function modifier_item_radiance_lua:OnDestroy()
	if not IsServer() then
		return
	end
	for _, mod in pairs(self:GetCaster():FindAllModifiersByName("modifier_item_radiance_aura_lua")) do
		if mod:GetAbility() == self:GetAbility() then
			mod:Destroy()
		end
	end
end

function modifier_item_radiance_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_EVASION_CONSTANT
	}
end

function modifier_item_radiance_lua:GetModifierPreAttack_BonusDamage()
	return self:GetAbility():GetSpecialValueFor("bonus_damage")
end

function modifier_item_radiance_lua:GetModifierEvasion_Constant()
	return self:GetAbility():GetSpecialValueFor("evasion")
end

modifier_item_radiance_aura_lua = class({})
--Classifications template
function modifier_item_radiance_aura_lua:IsHidden()
	return true
end

function modifier_item_radiance_aura_lua:IsDebuff()
	return false
end

function modifier_item_radiance_aura_lua:IsPurgable()
	return false
end

function modifier_item_radiance_aura_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_radiance_aura_lua:IsStunDebuff()
	return false
end

function modifier_item_radiance_aura_lua:RemoveOnDeath()
	return false
end

function modifier_item_radiance_aura_lua:DestroyOnExpire()
	return false
end

function modifier_item_radiance_aura_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_item_radiance_aura_lua:IsAura()
	return not self:GetParent():IsIllusion()
end

function modifier_item_radiance_aura_lua:GetModifierAura()
	return "modifier_item_radiance_aura_damage_lua"
end

function modifier_item_radiance_aura_lua:GetAuraRadius()
	return self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_item_radiance_aura_lua:GetAuraDuration()
	return 0.5
end

function modifier_item_radiance_aura_lua:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_item_radiance_aura_lua:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_item_radiance_aura_lua:GetAuraSearchFlags()
	return 0
end

modifier_item_radiance_aura_damage_lua = class({})
--Classifications template
function modifier_item_radiance_aura_damage_lua:IsHidden()
	return false
end

function modifier_item_radiance_aura_damage_lua:IsDebuff()
	return true
end

function modifier_item_radiance_aura_damage_lua:IsPurgable()
	return false
end

function modifier_item_radiance_aura_damage_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_radiance_aura_damage_lua:IsStunDebuff()
	return false
end

function modifier_item_radiance_aura_damage_lua:RemoveOnDeath()
	return true
end

function modifier_item_radiance_aura_damage_lua:DestroyOnExpire()
	return true
end

function modifier_item_radiance_aura_damage_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_radiance_aura_damage_lua:OnCreated()
	if not IsServer() then
		return
	end
	if self:GetAuraOwner():IsIllusion() then
		self.damage = self:GetAbility():GetSpecialValueFor("aura_damage_illusions")
	else
		self.damage = self:GetAbility():GetSpecialValueFor("aura_damage")
	end
	if self:GetParent():IsIllusion() then
		self.damage = self.damage * 1.5
	end
	self.damage_table = {
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = self.damage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = 0,
		ability = self:GetAbility()
	}
	self:StartIntervalThink(1)
	Timers:CreateTimer(0.03,function()
		if self:IsNull() then
			return
		end
		local c = self:GetCaster():GetCountItemsInInventoryAndBackpack(self:GetAbility())
		if c > 1 then
			self:SetStackCount(c)
		else
			self:SetStackCount(0)
		end
		return FrameTime()
	end)
	self.pcf = ParticleManager:CreateParticle("particles/items2_fx/radiance.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControl(self.pcf, 0, self:GetParent():GetAbsOrigin())
	ParticleManager:SetParticleControl(self.pcf, 1, self:GetCaster():GetAbsOrigin())
	self:AddParticle(self.pcf, false, false, -1, false, false)
end

function modifier_item_radiance_aura_damage_lua:OnIntervalThink()
	self.damage_table.damage = self.damage * math.max(self:GetStackCount(), 1)
	ApplyDamage(self.damage_table)
	ParticleManager:SetParticleControl(self.pcf, 0, self:GetParent():GetAbsOrigin())
	ParticleManager:SetParticleControl(self.pcf, 1, self:GetCaster():GetAbsOrigin())
end

function modifier_item_radiance_aura_damage_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MISS_PERCENTAGE,
	}
end

function modifier_item_radiance_aura_damage_lua:GetModifierMiss_Percentage()
	return self:GetAbility():GetSpecialValueFor("blind_pct") * math.max(self:GetStackCount(), 1)
end