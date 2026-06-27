LinkLuaModifier( "modifier_antimage_mana_break_lua", "heroes/antimage/antimage_mana_break_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_antimage_mana_break_lua_active", "heroes/antimage/antimage_mana_break_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_antimage_mana_break_lua_aura_effect", "heroes/antimage/antimage_mana_break_lua.lua", LUA_MODIFIER_MOTION_NONE )

antimage_mana_break_lua = class({})

function antimage_mana_break_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "antimage_mana_break_30lvl"
	end
	return "antimage_mana_break"
end

function antimage_mana_break_lua:GetBehavior()
	if self:bIsUpgraded() then
		return DOTA_ABILITY_BEHAVIOR_NO_TARGET
	end
	return DOTA_ABILITY_BEHAVIOR_PASSIVE
end

function antimage_mana_break_lua:GetCastRange(vLocation, hTarget)
	if self:bIsUpgraded() then
		return 1200
	end
	return 0
end

function antimage_mana_break_lua:GetManaCost(iLevel)
	if self:bIsUpgraded() then
		return 75
	end
	return 0
end

function antimage_mana_break_lua:GetCooldown(iLevel)
	if self:bIsUpgraded() then
		return 60
	end
	return 0
end

function antimage_mana_break_lua:OnUpgrade()
	if not self.main_ability then
		self.main_ability = self:GetCaster():AddAbility("antimage_mana_break")
		self.main_ability:SetHidden(true)
	end
	self.main_ability:SetLevel(self:GetLevel())
end

-- function antimage_mana_break_lua:GetIntrinsicModifierName()
-- 	return "modifier_antimage_mana_break_lua"
-- end

function antimage_mana_break_lua:OnSpellStart()
	EmitSoundOn("Hero_KeeperOfTheLight.ManaLeak.Cast", self:GetCaster())
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_antimage_mana_break_lua_active", {duration = 5})
end

modifier_antimage_mana_break_lua = class({})
function modifier_antimage_mana_break_lua:IsHidden() return true end
function modifier_antimage_mana_break_lua:IsDebuff() return false end
function modifier_antimage_mana_break_lua:IsPurgable() return false end
function modifier_antimage_mana_break_lua:IsPurgeException() return false end
function modifier_antimage_mana_break_lua:IsStunDebuff() return false end
function modifier_antimage_mana_break_lua:RemoveOnDeath() return false end
function modifier_antimage_mana_break_lua:DestroyOnExpire() return false end

function modifier_antimage_mana_break_lua:OnCreated()
	self.percent_damage_per_burn = self:GetAbility():GetSpecialValueFor("percent_damage_per_burn") / 100
	self.mana_per_hit = self:GetAbility():GetSpecialValueFor("mana_per_hit")
	self.mana_per_hit_pct = self:GetAbility():GetSpecialValueFor("mana_per_hit_pct") / 100
	self.illusion_percentage = self:GetAbility():GetSpecialValueFor("illusion_percentage") / 100
	if self:GetParent():IsIllusion() then
		self.mana_per_hit = self.mana_per_hit * self.illusion_percentage
		self.mana_per_hit_pct = self.mana_per_hit_pct * self.illusion_percentage
	end
end

function modifier_antimage_mana_break_lua:OnRefresh()
	self:OnCreated()
end

function modifier_antimage_mana_break_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL
	}
end

function modifier_antimage_mana_break_lua:GetModifierProcAttack_BonusDamage_Physical(data)
	if self:GetParent():PassivesDisabled() then return end
	local result = UnitFilter(
		data.target,
		DOTA_UNIT_TARGET_TEAM_ENEMY,
		DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP,
		DOTA_UNIT_TARGET_FLAG_MANA_ONLY,
		self:GetParent():GetTeamNumber()
	)
	if result == UF_SUCCESS then
		local real_mana = data.target:GetMaxMana() * self.mana_per_hit_pct + self.mana_per_hit
		local mana_burn =  math.min( data.target:GetMana(), real_mana )
		data.target:Script_ReduceMana( mana_burn, self:GetAbility() )

		local effect_cast = ParticleManager:CreateParticle( "particles/generic_gameplay/generic_manaburn.vpcf", PATTACH_ABSORIGIN, data.target )
		ParticleManager:ReleaseParticleIndex( effect_cast )
		EmitSoundOn( "Hero_Antimage.ManaBreak", data.target )

		return mana_burn * self.percent_damage_per_burn
	end
end

modifier_antimage_mana_break_lua_active = class({})
function modifier_antimage_mana_break_lua_active:IsHidden() return false end
function modifier_antimage_mana_break_lua_active:IsDebuff() return false end
function modifier_antimage_mana_break_lua_active:IsPurgable() return false end
function modifier_antimage_mana_break_lua_active:IsPurgeException() return false end
function modifier_antimage_mana_break_lua_active:IsStunDebuff() return false end
function modifier_antimage_mana_break_lua_active:RemoveOnDeath() return true end
function modifier_antimage_mana_break_lua_active:DestroyOnExpire() return true end

function modifier_antimage_mana_break_lua_active:IsAura() return true end
function modifier_antimage_mana_break_lua_active:GetModifierAura() return "modifier_antimage_mana_break_lua_aura_effect" end
function modifier_antimage_mana_break_lua_active:GetAuraRadius() return 1000 end
function modifier_antimage_mana_break_lua_active:GetAuraDuration() return 0.1 end
function modifier_antimage_mana_break_lua_active:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_antimage_mana_break_lua_active:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end
function modifier_antimage_mana_break_lua_active:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_MANA_ONLY end

modifier_antimage_mana_break_lua_aura_effect = class({})
function modifier_antimage_mana_break_lua_aura_effect:IsHidden() return false end
function modifier_antimage_mana_break_lua_aura_effect:IsDebuff() return true end
function modifier_antimage_mana_break_lua_aura_effect:IsPurgable() return false end
function modifier_antimage_mana_break_lua_aura_effect:IsPurgeException() return false end
function modifier_antimage_mana_break_lua_aura_effect:IsStunDebuff() return false end
function modifier_antimage_mana_break_lua_aura_effect:RemoveOnDeath() return true end
function modifier_antimage_mana_break_lua_aura_effect:DestroyOnExpire() return true end

function modifier_antimage_mana_break_lua_aura_effect:OnCreated()
	if not IsServer() then return end
	EmitSoundOn("Hero_KeeperOfTheLight.ManaLeak.Target.FP", self:GetParent())
	self:StartIntervalThink(FrameTime())
end

function modifier_antimage_mana_break_lua_aura_effect:OnIntervalThink()
	if self:GetParent():IsMoving() then
		self:GetParent():Script_ReduceMana(self:GetParent():GetMaxMana() * FrameTime() * 0.2, self)
		local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_keeper_of_the_light/keeper_mana_leak.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
		ParticleManager:ReleaseParticleIndex(particle)
	end
end

function modifier_antimage_mana_break_lua_aura_effect:OnDestroy()
	if not IsServer() then return end
	StopSoundOn("Imba.Hero_KeeperOfTheLight.ManaLeak.Target.FP", self:GetParent())
end

function modifier_antimage_mana_break_lua_aura_effect:CheckState()
	return {
		[MODIFIER_STATE_TETHERED] = true
	}
end