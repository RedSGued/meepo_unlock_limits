axe_counter_helix_lua = class({})

function axe_counter_helix_lua:GetCooldown(iLevel)
	if self:bIsUpgraded() then
		return 0
	end
	return self:GetSpecialValueFor("AbilityCooldown")
end

function axe_counter_helix_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "axe_counter_helix_30lvl"
    end
    return "axe_counter_helix"
end

function axe_counter_helix_lua:OnAbilityUpgrade(hUpgradeAbility)
	if hUpgradeAbility:GetAbilityName() == "axe_culling_blade_30lvl" then 
		local culling_blade = self:GetCaster():FindAbilityByName("axe_culling_blade")
		if culling_blade then
			culling_blade:SetLevel(hUpgradeAbility:GetLevel())
		end
	end
	if not self.axe_berserkers_call_30lvl and hUpgradeAbility:GetAbilityName() == "axe_berserkers_call" and hUpgradeAbility:bIsUpgraded() then
		self.axe_berserkers_call_30lvl = true
		local abi = self:GetCaster():AddAbility("axe_berserkers_call_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("axe_berserkers_call", "axe_berserkers_call_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_axe_berserkers_call_30lvl", {})
	end
	if not self.axe_battle_hunger_30lvl and hUpgradeAbility:GetAbilityName() == "axe_battle_hunger" and hUpgradeAbility:bIsUpgraded() then
		self.axe_battle_hunger_30lvl = true
		local abi = self:GetCaster():AddAbility("axe_battle_hunger_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("axe_battle_hunger", "axe_battle_hunger_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_axe_battle_hunger_30lvl", {})
	end
	if not self.axe_culling_blade_30lvl and hUpgradeAbility:GetAbilityName() == "axe_culling_blade" and hUpgradeAbility:bIsUpgraded() then
		self.axe_culling_blade_30lvl = true
		local abi = self:GetCaster():AddAbility("axe_culling_blade_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("axe_culling_blade", "axe_culling_blade_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_axe_culling_blade_30lvl", {})
	end
end

function axe_counter_helix_lua:GetIntrinsicModifierName()
	return "modifier_axe_counter_helix_lua"
end

LinkLuaModifier("modifier_axe_counter_helix_lua", "heroes/axe/axe_counter_helix_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_axe_berserkers_call_30lvl", "heroes/axe/axe_counter_helix_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_axe_battle_hunger_30lvl", "heroes/axe/axe_counter_helix_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_axe_counter_helix_lua_damage_reduction", "heroes/axe/axe_counter_helix_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_axe_culling_blade_30lvl", "heroes/axe/axe_counter_helix_lua.lua", LUA_MODIFIER_MOTION_NONE)

modifier_axe_counter_helix_lua = class({})
--Classifications template
function modifier_axe_counter_helix_lua:IsHidden()
	return false
end

function modifier_axe_counter_helix_lua:IsDebuff()
	return false
end

function modifier_axe_counter_helix_lua:IsPurgable()
	return false
end

function modifier_axe_counter_helix_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_axe_counter_helix_lua:IsStunDebuff()
	return false
end

function modifier_axe_counter_helix_lua:RemoveOnDeath()
	return false
end

function modifier_axe_counter_helix_lua:DestroyOnExpire()
	return false
end

function modifier_axe_counter_helix_lua:OnCreated()
	if not IsServer() then
		return
	end
	self:SetStackCount(self:GetAbility():GetSpecialValueFor("trigger_attacks"))
end

function modifier_axe_counter_helix_lua:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

function modifier_axe_counter_helix_lua:CustomOnAttackLanded(data)
	if self:GetCaster():PassivesDisabled() then return end
	if data.attacker:GetTeamNumber()==data.target:GetTeamNumber() then return end
	if data.attacker:IsOther() or data.attacker:IsBuilding() then return end

	local trigger_attacks = self:GetAbility():GetSpecialValueFor("trigger_attacks")
	
	if data.target == self:GetParent() then
		if self:GetStackCount() == 0 or trigger_attacks < self:GetStackCount() then
			self:HelixDamage()

			self:SetStackCount(trigger_attacks)
			self:GetAbility():UseResources( false, false, false, true )
		else
			self:DecrementStackCount()
		end
	elseif data.attacker == self:GetParent() and self:GetCaster():HasScepter() then
		if self:GetStackCount() == 0 or trigger_attacks < self:GetStackCount() then
			self:HelixDamage()

			self:SetStackCount(trigger_attacks)
			self:GetAbility():UseResources( false, false, false, true )
		else
			self:DecrementStackCount()
		end
	end
end

function modifier_axe_counter_helix_lua:CustomOnTakeDamage(data)
	if data.unit == self:GetParent() and data.inflictor then
		if self:GetAbility():bIsUpgraded() then
			if data and FlagExist(data.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) then return end
			if self:GetCaster():PassivesDisabled() then return end
			if data.attacker:GetTeamNumber()==data.target:GetTeamNumber() then return end
			if data.attacker:IsOther() or data.attacker:IsBuilding() then return end
			
			local trigger_attacks = self:GetAbility():GetSpecialValueFor("trigger_attacks")
			
			if self:GetStackCount() == 0 or trigger_attacks < self:GetStackCount() then
				self:HelixDamage()

				self:SetStackCount(trigger_attacks)
				self:GetAbility():UseResources( false, false, false, true )
			else
				self:DecrementStackCount()
			end
		end
	end
end

function modifier_axe_counter_helix_lua:HelixDamage()
	local HasScepter = self:GetCaster():HasScepter()
	local debuff_duration = self:GetAbility():GetSpecialValueFor("debuff_duration")
	local damage = self:GetAbility():GetSpecialValueFor("damage")
	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetAbility():GetSpecialValueFor("radius"),  DOTA_UNIT_TARGET_TEAM_ENEMY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
	for _,unit in pairs(units) do
		ApplyDamage({
			victim = unit,
			attacker = self:GetParent(),
			damage = damage,
			damage_type = DAMAGE_TYPE_PURE,
			damage_flags = 0,
			ability = self:GetAbility()
		})
		if HasScepter then
			unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_axe_counter_helix_lua_damage_reduction", {duration = debuff_duration * (1 - unit:GetStatusResistance())})
		end
	end

	self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_3)
	local effect_cast = ParticleManager:CreateParticle( ParticleManager:GetParticleReplacement("particles/units/heroes/hero_axe/axe_attack_blur_counterhelix.vpcf", self:GetCaster()), PATTACH_POINT_FOLLOW, self:GetParent() )
	ParticleManager:ReleaseParticleIndex( effect_cast )

	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_axe/axe_counterhelix.vpcf", PATTACH_POINT_FOLLOW, self:GetParent() )
	ParticleManager:ReleaseParticleIndex( effect_cast )
	EmitSoundOn( "Hero_Axe.CounterHelix", self:GetParent() )
end

modifier_axe_counter_helix_lua_damage_reduction = class({})
--Classifications template
function modifier_axe_counter_helix_lua_damage_reduction:IsHidden()
	return false
end

function modifier_axe_counter_helix_lua_damage_reduction:IsDebuff()
	return true
end

function modifier_axe_counter_helix_lua_damage_reduction:IsPurgable()
	return true
end

function modifier_axe_counter_helix_lua_damage_reduction:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_axe_counter_helix_lua_damage_reduction:IsStunDebuff()
	return false
end

function modifier_axe_counter_helix_lua_damage_reduction:RemoveOnDeath()
	return true
end

function modifier_axe_counter_helix_lua_damage_reduction:DestroyOnExpire()
	return true
end

function modifier_axe_counter_helix_lua_damage_reduction:OnCreated()
	if not IsServer() then
		return
	end
	self.max_stacks = self:GetAbility():GetSpecialValueFor("max_stacks")
	self:SetStackCount(1)
end

function modifier_axe_counter_helix_lua_damage_reduction:OnRefresh()
	if not IsServer() then
		return
	end
	self:SetStackCount(math.min(self:GetStackCount() + 1, self.max_stacks))
end

function modifier_axe_counter_helix_lua_damage_reduction:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE
	}
end

function modifier_axe_counter_helix_lua_damage_reduction:GetModifierDamageOutgoing_Percentage(data)
	if data and data.target == self:GetCaster() then
		return -self:GetAbility():GetSpecialValueFor("damage_reduction") * self:GetStackCount()
	end
end

modifier_axe_culling_blade_30lvl = class({})
--Classifications template
function modifier_axe_culling_blade_30lvl:IsHidden()
	return true
end

function modifier_axe_culling_blade_30lvl:IsDebuff()
	return false
end

function modifier_axe_culling_blade_30lvl:IsPurgable()
	return false
end

function modifier_axe_culling_blade_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_axe_culling_blade_30lvl:IsStunDebuff()
	return false
end

function modifier_axe_culling_blade_30lvl:RemoveOnDeath()
	return false
end

function modifier_axe_culling_blade_30lvl:DestroyOnExpire()
	return false
end

function modifier_axe_culling_blade_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_EVENT_ON_DEATH
	}
end

function modifier_axe_culling_blade_30lvl:CustomOnTakeDamage(data)
	if data.attacker == self:GetParent() and data.inflictor and data.inflictor == self:GetAbility() then
		if self:GetParent().lock_loop then
			return
		end
		self:GetParent().lock_loop = true
		local real_helth = data.unit:GetHealth() + data.damage
		local bonus = self:GetParent():GetKills() / 100
		if (real_helth / data.unit:GetMaxHealth()) <= (bonus + 0.5) then
			data.unit:Kill(self:GetAbility(), self:GetParent())
		end
		self:GetParent().lock_loop = false
	end
end

function modifier_axe_culling_blade_30lvl:CustomOnDeath(event)
	if event.attacker == self:GetParent() and event.inflictor == self:GetAbility() then
		local mod = event.attacker:FindModifierByName("modifier_axe_coat_of_blood")
		if mod then
			for i=1, 2 do
				mod:IncrementStackCount()
			end
		end
	end
end

modifier_axe_battle_hunger_30lvl = class({})
--Classifications template
function modifier_axe_battle_hunger_30lvl:IsHidden()
	return true
end

function modifier_axe_battle_hunger_30lvl:IsDebuff()
	return false
end

function modifier_axe_battle_hunger_30lvl:IsPurgable()
	return false
end

function modifier_axe_battle_hunger_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_axe_battle_hunger_30lvl:IsStunDebuff()
	return false
end

function modifier_axe_battle_hunger_30lvl:RemoveOnDeath()
	return false
end

function modifier_axe_battle_hunger_30lvl:DestroyOnExpire()
	return false
end

function modifier_axe_battle_hunger_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_MODIFIER_ADDED
	}
end

function modifier_axe_battle_hunger_30lvl:OnModifierAdded(data)
	local buffName = data.added_buff:GetName()
	if data.added_buff:GetCaster() == self:GetCaster() then
		if buffName == "modifier_axe_battle_hunger" or buffName == "modifier_axe_battle_hunger_30lvl" then
			local mod_s = data.unit:FindAllModifiersByName("modifier_axe_battle_hunger")
			local mod_s_30 = data.unit:FindAllModifiersByName("modifier_axe_battle_hunger_30lvl")
			local c = 0
			for _,m in pairs(mod_s) do
				if m:GetAbility():GetName() == "axe_battle_hunger" or m:GetAbility():GetName() == "axe_battle_hunger_30lvl" then
					c = c + 1
				end
			end
			for _,m in pairs(mod_s_30) do
				if m:GetAbility():GetName() == "axe_battle_hunger" or m:GetAbility():GetName() == "axe_battle_hunger_30lvl" then
					c = c + 1
				end
			end
			if c >= 3 then
				data.unit:Kill(self:GetAbility(), self:GetCaster())
			end
		end
	end
end

modifier_axe_berserkers_call_30lvl = class({})
--Classifications template
function modifier_axe_berserkers_call_30lvl:IsHidden()
	return true
end

function modifier_axe_berserkers_call_30lvl:IsDebuff()
	return false
end

function modifier_axe_berserkers_call_30lvl:IsPurgable()
	return false
end

function modifier_axe_berserkers_call_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_axe_berserkers_call_30lvl:IsStunDebuff()
	return false
end

function modifier_axe_berserkers_call_30lvl:RemoveOnDeath()
	return false
end

function modifier_axe_berserkers_call_30lvl:DestroyOnExpire()
	return false
end

function modifier_axe_berserkers_call_30lvl:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MIN_HEALTH,
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
end

function modifier_axe_berserkers_call_30lvl:GetMinHealth(data)
	if self:GetParent():HasModifier("modifier_axe_berserkers_call_armor") then
		return 1
	end
end

function modifier_axe_berserkers_call_30lvl:CustomOnAbilityFullyCast(data)
	if data.unit == self:GetParent() and data.ability:GetName() == "axe_berserkers_call_30lvl" then
		local mod = self:GetParent():FindModifierByName("modifier_axe_berserkers_call_armor")
		if mod then
			EmitSoundOn("Hero_Dazzle.Shallow_Grave", self:GetCaster())
			local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_dazzle/dazzle_shallow_grave.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
			ParticleManager:SetParticleControl(pcf, 8, Vector(mod:GetRemainingTime(),mod:GetRemainingTime(),0))
			data.ability:SetFrozenCooldown(true)
			Timers:CreateTimer(mod:GetRemainingTime(),function()
				ParticleManager:DestroyParticle(pcf, true)
				ParticleManager:ReleaseParticleIndex(pcf)
				data.ability:SetFrozenCooldown(false)	
			end)  
		end
	end
end