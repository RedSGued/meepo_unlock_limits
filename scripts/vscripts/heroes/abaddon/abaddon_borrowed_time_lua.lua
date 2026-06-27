LinkLuaModifier( "modifier_abaddon_borrowed_time_lua", "heroes/abaddon/abaddon_borrowed_time_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_abaddon_borrowed_time_lua_30lvl", "heroes/abaddon/abaddon_borrowed_time_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_abaddon_borrowed_time_lua_disable_heal", "heroes/abaddon/abaddon_borrowed_time_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_abaddon_borrowed_time_lua_active", "heroes/abaddon/abaddon_borrowed_time_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_abaddon_borrowed_time_lua_active_aura", "heroes/abaddon/abaddon_borrowed_time_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_abaddon_borrowed_time_lua_active_aura_effect", "heroes/abaddon/abaddon_borrowed_time_lua.lua", LUA_MODIFIER_MOTION_NONE )

abaddon_borrowed_time_lua = class({})

function abaddon_borrowed_time_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "abaddon_borrowed_time_30lvl"
    end
    return "abaddon_borrowed_time"
end

function abaddon_borrowed_time_lua:OnSpellStart()
	local duration = self:GetSpecialValueFor("duration")
	if self:GetCaster():HasScepter() then
		duration = self:GetSpecialValueFor("duration_scepter")
	end
	EmitSoundOn("Hero_Abaddon.BorrowedTime", self:GetCaster())
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_abaddon_borrowed_time_lua_active", {duration = duration})
	self:GetCaster():Purge(false, true, false, true, true)
	if self:bIsUpgraded() then
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_abaddon_borrowed_time_lua_30lvl", {duration = duration})
	end
end

function abaddon_borrowed_time_lua:GetIntrinsicModifierName()
	return "modifier_abaddon_borrowed_time_lua"
end

modifier_abaddon_borrowed_time_lua = class({})
--Classifications template
function modifier_abaddon_borrowed_time_lua:IsHidden()
	return true
end

function modifier_abaddon_borrowed_time_lua:IsDebuff()
	return false
end

function modifier_abaddon_borrowed_time_lua:IsPurgable()
	return false
end

function modifier_abaddon_borrowed_time_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_abaddon_borrowed_time_lua:IsStunDebuff()
	return false
end

function modifier_abaddon_borrowed_time_lua:RemoveOnDeath()
	return false
end

function modifier_abaddon_borrowed_time_lua:DestroyOnExpire()
	return false
end

function modifier_abaddon_borrowed_time_lua:OnCreated()
	if not IsServer() then
		return
	end
	self.hp_threshold = self:GetAbility():GetSpecialValueFor("hp_threshold")
end

function modifier_abaddon_borrowed_time_lua:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

function modifier_abaddon_borrowed_time_lua:CustomOnTakeDamage(data)
	if data.unit == self:GetParent() then
		if self:GetParent():PassivesDisabled() then return end
		if self:GetAbility():IsCooldownReady() and (self:GetParent():GetHealth() - data.damage) < self.hp_threshold then
			self:GetAbility():OnSpellStart()
			self:GetAbility():UseResources(true, false, false, true)
		end
	end
end

modifier_abaddon_borrowed_time_lua_active = class({})
--Classifications template
function modifier_abaddon_borrowed_time_lua_active:IsHidden()
	return false
end

function modifier_abaddon_borrowed_time_lua_active:IsDebuff()
	return false
end

function modifier_abaddon_borrowed_time_lua_active:IsPurgable()
	return false
end

function modifier_abaddon_borrowed_time_lua_active:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_abaddon_borrowed_time_lua_active:IsStunDebuff()
	return false
end

function modifier_abaddon_borrowed_time_lua_active:RemoveOnDeath()
	return true
end

function modifier_abaddon_borrowed_time_lua_active:DestroyOnExpire()
	return true
end

function modifier_abaddon_borrowed_time_lua_active:OnCreated()
	if not IsServer() then return end
	self:GetAbility():EndCooldown()
	self:GetAbility():SetActivated(false)
end

function modifier_abaddon_borrowed_time_lua_active:OnDestroy()
	if not IsServer() then return end
	self:GetAbility():SetActivated(true)
	self:GetAbility():UseResources(false, false, false, true)
end

function modifier_abaddon_borrowed_time_lua_active:OnRefresh()
	self:OnCreated()
end

function modifier_abaddon_borrowed_time_lua_active:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
	}
end

function modifier_abaddon_borrowed_time_lua_active:GetModifierIncomingDamage_Percentage(params)
	if params.damage < 0 then return end
    self:GetCaster():HealWithParams(params.damage, self:GetAbility(), false, false, self:GetParent(), false)
	ParticleManager:CreateParticle("particles/units/heroes/hero_abaddon/abaddon_borrowed_time_heal.vpcf", PATTACH_POINT_FOLLOW, self:GetParent() )
	return -200
end

function modifier_abaddon_borrowed_time_lua_active:GetEffectName()
	return "particles/units/heroes/hero_abaddon/abaddon_borrowed_time.vpcf"
end

function modifier_abaddon_borrowed_time_lua_active:GetStatusEffectName()
	return "particles/status_fx/status_effect_abaddon_borrowed_time.vpcf"
end

function modifier_abaddon_borrowed_time_lua_active:StatusEffectPriority()
	return 10
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_abaddon_borrowed_time_lua_active:IsAura()
	return self:GetCaster():HasScepter()
end

function modifier_abaddon_borrowed_time_lua_active:GetModifierAura()
	return "modifier_abaddon_borrowed_time_lua_active_aura_effect"
end

function modifier_abaddon_borrowed_time_lua_active:GetAuraRadius()
	return self:GetAbility():GetSpecialValueFor("redirect_range_scepter")
end

function modifier_abaddon_borrowed_time_lua_active:GetAuraDuration()
	return 0.1
end

function modifier_abaddon_borrowed_time_lua_active:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_abaddon_borrowed_time_lua_active:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_abaddon_borrowed_time_lua_active:GetAuraSearchFlags()
	return 0
end

modifier_abaddon_borrowed_time_lua_active_aura_effect = class({})
--Classifications template
function modifier_abaddon_borrowed_time_lua_active_aura_effect:IsHidden()
	return false
end

function modifier_abaddon_borrowed_time_lua_active_aura_effect:IsDebuff()
	return false
end

function modifier_abaddon_borrowed_time_lua_active_aura_effect:IsPurgable()
	return false
end

function modifier_abaddon_borrowed_time_lua_active_aura_effect:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_abaddon_borrowed_time_lua_active_aura_effect:IsStunDebuff()
	return false
end

function modifier_abaddon_borrowed_time_lua_active_aura_effect:RemoveOnDeath()
	return true
end

function modifier_abaddon_borrowed_time_lua_active_aura_effect:DestroyOnExpire()
	return true
end

function modifier_abaddon_borrowed_time_lua_active_aura_effect:OnCreated()
	if not IsServer() then
		return
	end
	self.abaddon_death_coil_lua = self:GetCaster():FindAbilityByName("abaddon_death_coil_lua")
	self.ally_threshold_scepter = self:GetAbility():GetSpecialValueFor("ally_threshold_scepter")
end

function modifier_abaddon_borrowed_time_lua_active_aura_effect:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

function modifier_abaddon_borrowed_time_lua_active_aura_effect:CustomOnTakeDamage(data)
	if data.unit == self:GetParent() then
		self.ally_threshold_scepter = self.ally_threshold_scepter - data.damage
		if self.ally_threshold_scepter <= 0 then
			if self.abaddon_death_coil_lua:GetLevel() > 0 then
				self.abaddon_death_coil_lua:FireCoil(self:GetParent())
				self.ally_threshold_scepter = self:GetAbility():GetSpecialValueFor("ally_threshold_scepter")
			end
		end
	end
end

modifier_abaddon_borrowed_time_lua_30lvl = class({})
--Classifications template
function modifier_abaddon_borrowed_time_lua_30lvl:IsHidden()
	return false
end

function modifier_abaddon_borrowed_time_lua_30lvl:IsDebuff()
	return false
end

function modifier_abaddon_borrowed_time_lua_30lvl:IsPurgable()
	return false
end

function modifier_abaddon_borrowed_time_lua_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_abaddon_borrowed_time_lua_30lvl:IsStunDebuff()
	return false
end

function modifier_abaddon_borrowed_time_lua_30lvl:RemoveOnDeath()
	return true
end

function modifier_abaddon_borrowed_time_lua_30lvl:DestroyOnExpire()
	return true
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_abaddon_borrowed_time_lua_30lvl:IsAura()
	return true
end

function modifier_abaddon_borrowed_time_lua_30lvl:GetModifierAura()
	return "modifier_abaddon_borrowed_time_lua_disable_heal"
end

function modifier_abaddon_borrowed_time_lua_30lvl:GetAuraRadius()
	return 2000
end

function modifier_abaddon_borrowed_time_lua_30lvl:GetAuraDuration()
	return 0.5
end

function modifier_abaddon_borrowed_time_lua_30lvl:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_abaddon_borrowed_time_lua_30lvl:GetAuraSearchType()
	return DOTA_UNIT_TARGET_ALL
end

function modifier_abaddon_borrowed_time_lua_30lvl:GetAuraSearchFlags()
	return 0
end

function modifier_abaddon_borrowed_time_lua_30lvl:GetAuraEntityReject(target)
	if self:GetCaster() == target then
		return true
	end
	return false
end

modifier_abaddon_borrowed_time_lua_disable_heal = class({})
--Classifications template
function modifier_abaddon_borrowed_time_lua_disable_heal:IsHidden()
	return false
end

function modifier_abaddon_borrowed_time_lua_disable_heal:IsDebuff()
	return true
end

function modifier_abaddon_borrowed_time_lua_disable_heal:IsPurgable()
	return false
end

function modifier_abaddon_borrowed_time_lua_disable_heal:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_abaddon_borrowed_time_lua_disable_heal:IsStunDebuff()
	return false
end

function modifier_abaddon_borrowed_time_lua_disable_heal:RemoveOnDeath()
	return true
end

function modifier_abaddon_borrowed_time_lua_disable_heal:DestroyOnExpire()
	return true
end

function modifier_abaddon_borrowed_time_lua_disable_heal:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_DISABLE_HEALING
	}
end

function modifier_abaddon_borrowed_time_lua_disable_heal:GetDisableHealing()
	return 1
end