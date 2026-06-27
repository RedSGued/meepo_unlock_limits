LinkLuaModifier( "modifier_skeleton_king_mortal_strike_lua", "heroes/skeleton_king/skeleton_king_mortal_strike_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_skeleton_king_hellfire_blast_30lvl", "heroes/skeleton_king/skeleton_king_mortal_strike_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_skeleton_king_reincarnation_30lvl", "heroes/skeleton_king/skeleton_king_mortal_strike_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_skeleton_king_hellfire_blast_30lvl_spirit", "heroes/skeleton_king/skeleton_king_mortal_strike_lua.lua", LUA_MODIFIER_MOTION_NONE )

skeleton_king_mortal_strike_lua = class({})

function skeleton_king_mortal_strike_lua:OnAbilityUpgrade(hUpgradeAbility)
	if not self.skeleton_king_hellfire_blast_30lvl and hUpgradeAbility:GetAbilityName() == "skeleton_king_hellfire_blast" and hUpgradeAbility:bIsUpgraded() then
		self.skeleton_king_hellfire_blast_30lvl = true
		local abi = self:GetCaster():AddAbility("skeleton_king_hellfire_blast_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("skeleton_king_hellfire_blast", "skeleton_king_hellfire_blast_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_skeleton_king_hellfire_blast_30lvl", {})
	end
	if not self.skeleton_king_reincarnation_30lvl and hUpgradeAbility:GetAbilityName() == "skeleton_king_reincarnation" and hUpgradeAbility:bIsUpgraded() then
		self.skeleton_king_reincarnation_30lvl = true
		local abi = self:GetCaster():AddAbility("skeleton_king_reincarnation_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("skeleton_king_reincarnation", "skeleton_king_reincarnation_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_skeleton_king_reincarnation_30lvl", {})
	end
	if not self.skeleton_king_bone_guard and hUpgradeAbility:GetAbilityName() == "skeleton_king_bone_guard" and hUpgradeAbility:bIsUpgraded() then
		self.skeleton_king_bone_guard = true
		if not self:GetCaster():HasAbility("skeleton_king_spectral_blade") then
			local abi = self:GetCaster():AddAbility("skeleton_king_spectral_blade")
			abi:SetLevel(hUpgradeAbility:GetLevel())
			abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		end
	end
	if not self.skeleton_king_spectral_blade and hUpgradeAbility:GetAbilityName() == "skeleton_king_spectral_blade" and hUpgradeAbility:bIsUpgraded() then
		self.skeleton_king_spectral_blade = true
		if not self:GetCaster():HasAbility("skeleton_king_bone_guard") then
			local abi = self:GetCaster():AddAbility("skeleton_king_bone_guard")
			abi:SetLevel(hUpgradeAbility:GetLevel())
			abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
			self:GetCaster():SwapAbilities("skeleton_king_bone_guard", "skeleton_king_spectral_blade", true, true)
		end
	end

	if hUpgradeAbility:GetAbilityName() == "skeleton_king_spectral_blade" then
		local abi = self:GetCaster():FindAbilityByName("skeleton_king_bone_guard")
		if abi and abi:GetLevel() < hUpgradeAbility:GetLevel() then
			abi:SetLevel(hUpgradeAbility:GetLevel())
		end
	end
	if hUpgradeAbility:GetAbilityName() == "skeleton_king_bone_guard" then
		local abi = self:GetCaster():FindAbilityByName("skeleton_king_spectral_blade")
		if abi and abi:GetLevel() < hUpgradeAbility:GetLevel() then
			abi:SetLevel(hUpgradeAbility:GetLevel())
		end
	end
end

function skeleton_king_mortal_strike_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "skeleton_king_mortal_strike_30lvl"
    end
    return "skeleton_king_mortal_strike"
end

function skeleton_king_mortal_strike_lua:GetIntrinsicModifierName()
	return "modifier_skeleton_king_mortal_strike_lua"
end

modifier_skeleton_king_mortal_strike_lua = class({})
--Classifications template
function modifier_skeleton_king_mortal_strike_lua:IsHidden()
	return true
end

function modifier_skeleton_king_mortal_strike_lua:IsDebuff()
	return false
end

function modifier_skeleton_king_mortal_strike_lua:IsPurgable()
	return false
end

function modifier_skeleton_king_mortal_strike_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_skeleton_king_mortal_strike_lua:IsStunDebuff()
	return false
end

function modifier_skeleton_king_mortal_strike_lua:RemoveOnDeath()
	return false
end

function modifier_skeleton_king_mortal_strike_lua:DestroyOnExpire()
	return false
end

function modifier_skeleton_king_mortal_strike_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

function modifier_skeleton_king_mortal_strike_lua:GetModifierPreAttack_CriticalStrike(data)
	if self:GetParent():PassivesDisabled() then return end
	if self:GetAbility():IsCooldownReady() then
		self.record = data.record
		if self:GetCaster():HasModifier("modifier_skeleton_king_reincarnation_scepter_active") or self:GetCaster():HasModifier("modifier_skeleton_king_hellfire_blast_30lvl_spirit") then
			return self:GetAbility():GetSpecialValueFor("crit_mult") * 1.5
		end
		return self:GetAbility():GetSpecialValueFor("crit_mult")
	end
end

function modifier_skeleton_king_mortal_strike_lua:CustomOnAttackLanded(data)
	if data.attacker == self:GetParent() then
		if self:GetParent():PassivesDisabled() then return end
		if data.target:IsBuilding() then return end
		if self:GetAbility():IsCooldownReady() and self.record == data.record then
			if self:GetAbility():bIsUpgraded() then
				if not data.target:IsRealHero() then return end
				local mult = 1
				if self:GetCaster():HasModifier("modifier_skeleton_king_reincarnation_scepter_active") or self:GetCaster():HasModifier("modifier_skeleton_king_hellfire_blast_30lvl_spirit") then
					mult = 1.5
				end
				local damage = self:GetCaster():GetAverageTrueAttackDamage(nil) * self:GetAbility():GetSpecialValueFor("crit_mult") / 100 * mult * 0.3
				local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
				for _,unit in pairs(units) do
					if unit ~= data.target then
						ApplyDamage({
							victim = unit,
							attacker = self:GetCaster(),
							damage = damage,
							damage_type = DAMAGE_TYPE_PHYSICAL,
							damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL,
							ability = self:GetAbility()
						})
					end
				end
			end
			self:GetAbility():UseResources(false, false, false, true)
		end
	end
end

modifier_skeleton_king_hellfire_blast_30lvl = class({})
--Classifications template
function modifier_skeleton_king_hellfire_blast_30lvl:IsHidden()
	return true
end

function modifier_skeleton_king_hellfire_blast_30lvl:IsDebuff()
	return false
end

function modifier_skeleton_king_hellfire_blast_30lvl:IsPurgable()
	return false
end

function modifier_skeleton_king_hellfire_blast_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_skeleton_king_hellfire_blast_30lvl:IsStunDebuff()
	return false
end

function modifier_skeleton_king_hellfire_blast_30lvl:RemoveOnDeath()
	return false
end

function modifier_skeleton_king_hellfire_blast_30lvl:DestroyOnExpire()
	return false
end

function modifier_skeleton_king_hellfire_blast_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
end

function modifier_skeleton_king_hellfire_blast_30lvl:CustomOnAbilityFullyCast(data)
	if data.ability == self:GetAbility() then
		self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_skeleton_king_hellfire_blast_30lvl_spirit", {duration = 3})
	end
end

modifier_skeleton_king_hellfire_blast_30lvl_spirit = class({})
--Classifications template
function modifier_skeleton_king_hellfire_blast_30lvl_spirit:IsHidden()
	return false
end

function modifier_skeleton_king_hellfire_blast_30lvl_spirit:IsDebuff()
	return false
end

function modifier_skeleton_king_hellfire_blast_30lvl_spirit:IsPurgable()
	return false
end

function modifier_skeleton_king_hellfire_blast_30lvl_spirit:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_skeleton_king_hellfire_blast_30lvl_spirit:IsStunDebuff()
	return false
end

function modifier_skeleton_king_hellfire_blast_30lvl_spirit:RemoveOnDeath()
	return true
end

function modifier_skeleton_king_hellfire_blast_30lvl_spirit:DestroyOnExpire()
	return true
end

function modifier_skeleton_king_hellfire_blast_30lvl_spirit:OnCreated()
	if not IsServer() then
		return
	end
	local nfx = ParticleManager:CreateParticle("particles/units/heroes/hero_skeletonking/wraith_king_ghosts_ambient.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControlEnt(nfx, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	self:AddParticle(nfx, false, false, -1, false, false)
end

function modifier_skeleton_king_hellfire_blast_30lvl_spirit:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MIN_HEALTH
	}
end

function modifier_skeleton_king_hellfire_blast_30lvl_spirit:GetMinHealth()
	return 1
end

function modifier_skeleton_king_hellfire_blast_30lvl_spirit:GetStatusEffectName()
	return "particles/status_fx/status_effect_wraithking_ghosts.vpcf"
end

function modifier_skeleton_king_hellfire_blast_30lvl_spirit:StatusEffectPriority()
	return 10
end

modifier_skeleton_king_reincarnation_30lvl = class({})
--Classifications template
function modifier_skeleton_king_reincarnation_30lvl:IsHidden()
	return true
end

function modifier_skeleton_king_reincarnation_30lvl:IsDebuff()
	return false
end

function modifier_skeleton_king_reincarnation_30lvl:IsPurgable()
	return false
end

function modifier_skeleton_king_reincarnation_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_skeleton_king_reincarnation_30lvl:IsStunDebuff()
	return false
end

function modifier_skeleton_king_reincarnation_30lvl:RemoveOnDeath()
	return false
end

function modifier_skeleton_king_reincarnation_30lvl:DestroyOnExpire()
	return false
end

function modifier_skeleton_king_reincarnation_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_MODIFIER_ADDED,
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
end

function modifier_skeleton_king_reincarnation_30lvl:OnModifierAdded(data)
	if data.added_buff:GetName() == "modifier_skeleton_king_reincarnation_scepter_active" then
		self:GetAbility():SetFrozenCooldown(true)
		Timers:CreateTimer(FrameTime(),function()
			if not self:GetParent():HasModifier("modifier_skeleton_king_reincarnation_scepter_active") then
				self:GetAbility():SetFrozenCooldown(false)
			else
				return FrameTime()
			end
		end)
	end
end

function modifier_skeleton_king_reincarnation_30lvl:CustomOnAbilityFullyCast(data)
	if data.ability == self:GetAbility() then
		Timers:CreateTimer(3,function()
			local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_DEAD, FIND_ANY_ORDER, false)
			for _,unit in pairs(units) do
				if not unit:IsAlive() then
					unit:RespawnHero(false, false)
				end
			end
		end)
	end
end