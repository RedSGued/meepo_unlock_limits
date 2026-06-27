primal_beast_30_level_tracker = class({})

function primal_beast_30_level_tracker:Spawn()
	if not IsServer() then
		return
	end
	Timers:CreateTimer(0.1,function()
		self:SetLevel(1)
	end)
end

function primal_beast_30_level_tracker:OnAbilityUpgrade(hUpgradeAbility)
	if not self.primal_beast_onslaught_30lvl and hUpgradeAbility:GetAbilityName() == "primal_beast_onslaught" and hUpgradeAbility:bIsUpgraded() then
		self.primal_beast_onslaught_30lvl = true
		local abi = self:GetCaster():AddAbility("primal_beast_onslaught_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("primal_beast_onslaught", "primal_beast_onslaught_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), self, "modifier_primal_beast_onslaught_30lvl", {})
	end
	if not self.primal_beast_trample_30lvl and hUpgradeAbility:GetAbilityName() == "primal_beast_trample" and hUpgradeAbility:bIsUpgraded() then
		self.primal_beast_trample_30lvl = true
		local abi = self:GetCaster():AddAbility("primal_beast_trample_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("primal_beast_trample", "primal_beast_trample_30lvl", false, true)
	end
	if not self.primal_beast_uproar_30lvl and hUpgradeAbility:GetAbilityName() == "primal_beast_uproar" and hUpgradeAbility:bIsUpgraded() then
		self.primal_beast_uproar_30lvl = true
		local abi = self:GetCaster():AddAbility("primal_beast_uproar_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("primal_beast_uproar", "primal_beast_uproar_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), self, "modifier_primal_beast_uproar_30lvl", {})
	end
	if not self.primal_beast_pulverize_30lvl and hUpgradeAbility:GetAbilityName() == "primal_beast_pulverize" and hUpgradeAbility:bIsUpgraded() then
		self.primal_beast_pulverize_30lvl = true
		local abi = self:GetCaster():AddAbility("primal_beast_pulverize_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("primal_beast_pulverize", "primal_beast_pulverize_30lvl", false, true)
	end
end

LinkLuaModifier("modifier_primal_beast_uproar_30lvl", "heroes/primal_beast/primal_beast_30_level_tracker", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_primal_beast_onslaught_30lvl", "heroes/primal_beast/primal_beast_30_level_tracker", LUA_MODIFIER_MOTION_NONE)

modifier_primal_beast_uproar_30lvl = class({})
--Classifications template
function modifier_primal_beast_uproar_30lvl:IsHidden()
	return true
end

function modifier_primal_beast_uproar_30lvl:IsDebuff()
	return false
end

function modifier_primal_beast_uproar_30lvl:IsPurgable()
	return false
end

function modifier_primal_beast_uproar_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_primal_beast_uproar_30lvl:IsStunDebuff()
	return false
end

function modifier_primal_beast_uproar_30lvl:RemoveOnDeath()
	return false
end

function modifier_primal_beast_uproar_30lvl:DestroyOnExpire()
	return false
end

function modifier_primal_beast_uproar_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ABILITY_EXECUTED
	}
end

function modifier_primal_beast_uproar_30lvl:CustomOnAbilityExecuted(data)
	if data.unit == self:GetParent() and data.ability:GetAbilityName() == "primal_beast_uproar_30lvl" then
		local mod = data.unit:FindModifierByName("modifier_primal_beast_uproar")
		if mod then
			local damage = data.unit:GetHealth() * 0.1 * mod:GetStackCount()
			local units = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, 1200,  DOTA_UNIT_TARGET_TEAM_ENEMY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
			for _,unit in pairs(units) do
				ApplyDamage({
					victim = unit,
					attacker = self:GetParent(),
					damage = damage,
					damage_type = DAMAGE_TYPE_MAGICAL,
					ability = self:GetAbility()
				})
			end
		end
	end
end

modifier_primal_beast_onslaught_30lvl = class({})
--Classifications template
function modifier_primal_beast_onslaught_30lvl:IsHidden()
	return true
end

function modifier_primal_beast_onslaught_30lvl:IsDebuff()
	return false
end

function modifier_primal_beast_onslaught_30lvl:IsPurgable()
	return false
end

function modifier_primal_beast_onslaught_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_primal_beast_onslaught_30lvl:IsStunDebuff()
	return false
end

function modifier_primal_beast_onslaught_30lvl:RemoveOnDeath()
	return false
end

function modifier_primal_beast_onslaught_30lvl:DestroyOnExpire()
	return false
end

function modifier_primal_beast_onslaught_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
end

function modifier_primal_beast_onslaught_30lvl:CustomOnAbilityFullyCast(data)
	if data.unit == self:GetParent() and data.ability:GetAbilityName() == "primal_beast_onslaught_release" then
		local mod = self:GetParent():FindModifierByName("modifier_primal_beast_onslaught_windup")
		if mod then
			mod:Destroy()
		end
	end
end