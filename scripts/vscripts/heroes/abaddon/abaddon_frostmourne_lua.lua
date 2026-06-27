LinkLuaModifier( "modifier_abaddon_frostmourne_lua", "heroes/abaddon/abaddon_frostmourne_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_abaddon_frostmourne_lua_buff", "heroes/abaddon/abaddon_frostmourne_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_abaddon_frostmourne_lua_debuff", "heroes/abaddon/abaddon_frostmourne_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_abaddon_frostmourne_lua_debuff_30lvl", "heroes/abaddon/abaddon_frostmourne_lua.lua", LUA_MODIFIER_MOTION_NONE )

abaddon_frostmourne_lua = class({})

function abaddon_frostmourne_lua:GetIntrinsicModifierName()
	return "modifier_abaddon_frostmourne_lua"
end

modifier_abaddon_frostmourne_lua = class({})
--Classifications template
function modifier_abaddon_frostmourne_lua:IsHidden()
	return true
end

function modifier_abaddon_frostmourne_lua:IsDebuff()
	return false
end

function modifier_abaddon_frostmourne_lua:IsPurgable()
	return false
end

function modifier_abaddon_frostmourne_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_abaddon_frostmourne_lua:IsStunDebuff()
	return false
end

function modifier_abaddon_frostmourne_lua:RemoveOnDeath()
	return false
end

function modifier_abaddon_frostmourne_lua:DestroyOnExpire()
	return false
end

function modifier_abaddon_frostmourne_lua:OnCreated()
	self.duration = self:GetAbility():GetSpecialValueFor("slow_duration")
end

function modifier_abaddon_frostmourne_lua:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

function modifier_abaddon_frostmourne_lua:CustomOnAttackLanded(data)
	if data.attacker == self:GetParent() then
		if self:GetParent():PassivesDisabled() then return end
		if data.target:IsDebuffImmune() then return end
		self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_abaddon_frostmourne_lua_buff", {duration = self.duration})
		data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_abaddon_frostmourne_lua_debuff", {duration = self.duration * (1 - data.target:GetStatusResistance())})
	end
end

modifier_abaddon_frostmourne_lua_debuff = class({})
--Classifications template
function modifier_abaddon_frostmourne_lua_debuff:IsHidden()
	return false
end

function modifier_abaddon_frostmourne_lua_debuff:IsDebuff()
	return false
end

function modifier_abaddon_frostmourne_lua_debuff:IsPurgable()
	return true
end

function modifier_abaddon_frostmourne_lua_debuff:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_abaddon_frostmourne_lua_debuff:IsStunDebuff()
	return false
end

function modifier_abaddon_frostmourne_lua_debuff:RemoveOnDeath()
	return true
end

function modifier_abaddon_frostmourne_lua_debuff:DestroyOnExpire()
	return true
end

function modifier_abaddon_frostmourne_lua_debuff:OnCreated()
	if not IsServer() then
		return
	end
	if self:GetAbility():bIsUpgraded() then
		self:SetStackCount(1)
	end
	local curse_interval = self:GetAbility():GetSpecialValueFor("curse_interval")
	self.curse_dps = self:GetAbility():GetSpecialValueFor("curse_dps") * curse_interval
	if self:GetParent():IsBuilding() then
		self.curse_dps = self.curse_dps * self:GetAbility():GetSpecialValueFor("tower_dps_pct") / 100
	end
	self:StartIntervalThink(curse_interval)
end

function modifier_abaddon_frostmourne_lua_debuff:OnRefresh()
	if not IsServer() then
		return
	end
	if self:GetAbility():bIsUpgraded() then
		self:IncrementStackCount()
		if self:GetStackCount() >= 4 then
			self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_abaddon_frostmourne_lua_debuff_30lvl", {duration = 1.5 * (1 - self:GetParent():GetStatusResistance())})
			self:SetStackCount(0)
		end
	end
end

function modifier_abaddon_frostmourne_lua_debuff:OnIntervalThink()
	ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = self.curse_dps,
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = DOTA_DAMAGE_FLAG_NONE,
		ability = self:GetAbility()
	})
end

function modifier_abaddon_frostmourne_lua_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		-- MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

function modifier_abaddon_frostmourne_lua_debuff:GetModifierMoveSpeedBonus_Percentage()
	return -self:GetAbility():GetSpecialValueFor("curse_slow")
end

-- function modifier_abaddon_frostmourne_lua_debuff:GetModifierAttackSpeedBonus_Constant()
-- 	return -self:GetAbility():GetSpecialValueFor("curse_attack_speed")
-- end

function modifier_abaddon_frostmourne_lua_debuff:GetEffectName()
	return "particles/units/heroes/hero_abaddon/abaddon_frost_slow.vpcf"
end

modifier_abaddon_frostmourne_lua_buff = class({})
--Classifications template
function modifier_abaddon_frostmourne_lua_buff:IsHidden()
	return false
end

function modifier_abaddon_frostmourne_lua_buff:IsDebuff()
	return false
end

function modifier_abaddon_frostmourne_lua_buff:IsPurgable()
	return true
end

function modifier_abaddon_frostmourne_lua_buff:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_abaddon_frostmourne_lua_buff:IsStunDebuff()
	return false
end

function modifier_abaddon_frostmourne_lua_buff:RemoveOnDeath()
	return true
end

function modifier_abaddon_frostmourne_lua_buff:DestroyOnExpire()
	return true
end

function modifier_abaddon_frostmourne_lua_buff:DeclareFunctions()
	return {
		-- MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

-- function modifier_abaddon_frostmourne_lua_buff:GetModifierMoveSpeedBonus_Percentage()
-- 	return self:GetAbility():GetSpecialValueFor("curse_slow")
-- end

function modifier_abaddon_frostmourne_lua_buff:GetModifierAttackSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("curse_attack_speed")
end

function modifier_abaddon_frostmourne_lua_buff:GetEffectName()
	return "particles/units/heroes/hero_abaddon/abaddon_frost_buff.vpcf"
end

modifier_abaddon_frostmourne_lua_debuff_30lvl = class({})
--Classifications template
function modifier_abaddon_frostmourne_lua_debuff_30lvl:IsHidden()
	return false
end

function modifier_abaddon_frostmourne_lua_debuff_30lvl:IsDebuff()
	return true
end

function modifier_abaddon_frostmourne_lua_debuff_30lvl:IsPurgable()
	return true
end

function modifier_abaddon_frostmourne_lua_debuff_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_abaddon_frostmourne_lua_debuff_30lvl:IsStunDebuff()
	return false
end

function modifier_abaddon_frostmourne_lua_debuff_30lvl:RemoveOnDeath()
	return true
end

function modifier_abaddon_frostmourne_lua_debuff_30lvl:DestroyOnExpire()
	return true
end

function modifier_abaddon_frostmourne_lua_debuff_30lvl:OnCreated()
	if not IsServer() then
		return
	end
	EmitSoundOn( "hero_Crystal.frostbite", self:GetParent() )
end

function modifier_abaddon_frostmourne_lua_debuff_30lvl:OnDestroy()
	StopSoundOn( "hero_Crystal.frostbite", self:GetParent() )
end

function modifier_abaddon_frostmourne_lua_debuff_30lvl:CheckState()
	return {
		[MODIFIER_STATE_DISARMED] = true,
		[MODIFIER_STATE_ROOTED] = true,
		[MODIFIER_STATE_INVISIBLE] = false,
	}
end

function modifier_abaddon_frostmourne_lua_debuff_30lvl:GetEffectName()
	return "particles/units/heroes/hero_crystalmaiden/maiden_frostbite_buff.vpcf"
end

function modifier_abaddon_frostmourne_lua_debuff_30lvl:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end