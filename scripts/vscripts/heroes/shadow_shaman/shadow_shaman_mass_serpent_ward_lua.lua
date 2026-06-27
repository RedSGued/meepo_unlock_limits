shadow_shaman_mass_serpent_ward_lua = class({})

function shadow_shaman_mass_serpent_ward_lua:GetAOERadius()
	return self:GetSpecialValueFor("spawn_radius")
end

function shadow_shaman_mass_serpent_ward_lua:OnAbilityUpgrade(hUpgradeAbility)
	if not self.shadow_shaman_ether_shock_30lvl and hUpgradeAbility:GetAbilityName() == "shadow_shaman_ether_shock" and hUpgradeAbility:bIsUpgraded() then
		self.shadow_shaman_ether_shock_30lvl = true
		local abi = self:GetCaster():AddAbility("shadow_shaman_ether_shock_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("shadow_shaman_ether_shock", "shadow_shaman_ether_shock_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_shadow_shaman_ether_shock_30lvl", {})
	end
	if not self.shadow_shaman_shackles_30lvl and hUpgradeAbility:GetAbilityName() == "shadow_shaman_shackles" and hUpgradeAbility:bIsUpgraded() then
		self.shadow_shaman_shackles_30lvl = true
		local abi = self:GetCaster():AddAbility("shadow_shaman_shackles_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("shadow_shaman_shackles", "shadow_shaman_shackles_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_shadow_shaman_shackles_30lvl", {})
	end
	if not self.shadow_shaman_voodoo_30lvl and hUpgradeAbility:GetAbilityName() == "shadow_shaman_voodoo" and hUpgradeAbility:bIsUpgraded() then
		self.shadow_shaman_voodoo_30lvl = true
		local abi = self:GetCaster():AddAbility("shadow_shaman_voodoo_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("shadow_shaman_voodoo", "shadow_shaman_voodoo_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_shadow_shaman_voodoo_30lvl", {})
	end
end

function shadow_shaman_mass_serpent_ward_lua:OnUpgrade()
	local abi = self:GetCaster():FindAbilityByName("shadow_shaman_mass_serpent_ward")
	if abi then
		abi:SetLevel(self:GetLevel())
	end
end

function shadow_shaman_mass_serpent_ward_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "shadow_shaman_mass_serpent_ward_30lvl"
    end
    return "shadow_shaman_mass_serpent_ward"
end

function shadow_shaman_mass_serpent_ward_lua:OnSpellStart()
	if self:GetSpecialValueFor("is_mega_ward") == 1 then
		local damage = self:GetSpecialValueFor("damage_tooltip")
		local unit = CreateUnitByName("npc_dota_shadow_shaman_ward_1", self:GetCursorPosition(), true, self:GetCaster(), self:GetCaster(), self:GetCaster():GetTeamNumber())
		unit:SetBaseDamageMax(damage)
		unit:SetBaseDamageMin(damage)
		unit:SetControllableByPlayer(self:GetCaster():GetPlayerID(), false)
		local hp = unit:GetMaxHealth()
		unit:SetMaxHealth(hp * 10)
		unit:SetBaseMaxHealth(hp * 10)
		unit:SetHealth(hp * 10)
		unit:AddNewModifier(self:GetCaster(), self, "modifier_pips", {pips_count = hp * 5})
		unit:AddNewModifier(self:GetCaster(), self, "modifier_kill", {duration = 45})
		unit:SetModelScale(2)

		unit:AddNewModifier(self:GetCaster(), self, "modifier_shadow_shaman_mass_serpent_ward_lua", {})
	else
		local cursor_position = self:GetCursorPosition()
		local direction = (cursor_position - self:GetCaster():GetAbsOrigin()):Normalized()
		if cursor_position == self:GetAbsOrigin() then
			direction = (direction + self:GetCaster():GetForwardVector()):Normalized()
		end
		for i = 1, 10 do
			local damage = self:GetSpecialValueFor("damage_tooltip")
			local unit_origin = RotatePosition(Vector(0, 0, 0), QAngle(0, 36*i, 0), direction)*self:GetAOERadius() + cursor_position
			unit_origin = GetGroundPosition( unit_origin, nil )
			local unit = CreateUnitByName("npc_dota_shadow_shaman_ward_1", unit_origin, true, self:GetCaster(), self:GetCaster(), self:GetCaster():GetTeamNumber())
			unit:SetBaseDamageMax(damage)
			unit:SetBaseDamageMin(damage)
			unit:SetControllableByPlayer(self:GetCaster():GetPlayerID(), false)

			unit:AddNewModifier(self:GetCaster(), self, "modifier_pips", {pips_count = unit:GetMaxHealth() / 2})
			unit:AddNewModifier(self:GetCaster(), self, "modifier_kill", {duration = 45})
			unit:AddNewModifier(self:GetCaster(), self, "modifier_shadow_shaman_mass_serpent_ward_lua", {})
		end
	end
end

function shadow_shaman_mass_serpent_ward_lua:CreateWard(pos, duration)
	local damage = self:GetSpecialValueFor("damage_tooltip")
	local unit = CreateUnitByName("npc_dota_shadow_shaman_ward_1", pos, true, self:GetCaster(), self:GetCaster(), self:GetCaster():GetTeamNumber())
	unit:SetBaseDamageMax(damage)
	unit:SetBaseDamageMin(damage)
	unit:AddNewModifier(self:GetCaster(), self, "modifier_pips", {pips_count = unit:GetMaxHealth() / 2})
	unit:AddNewModifier(self:GetCaster(), self, "modifier_kill", {duration = duration})
	unit:AddNewModifier(self:GetCaster(), self, "modifier_shadow_shaman_mass_serpent_ward_lua", {})
	return unit
end

function shadow_shaman_mass_serpent_ward_lua:GetIntrinsicModifierName()
	return "modifier_shadow_shaman_mass_serpent_ward_lua_instic"
end

modifier_shadow_shaman_mass_serpent_ward_lua_instic = class({})
--Classifications template
function modifier_shadow_shaman_mass_serpent_ward_lua_instic:IsHidden()
	return true
end

function modifier_shadow_shaman_mass_serpent_ward_lua_instic:IsDebuff()
	return false
end

function modifier_shadow_shaman_mass_serpent_ward_lua_instic:IsPurgable()
	return false
end

function modifier_shadow_shaman_mass_serpent_ward_lua_instic:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_shadow_shaman_mass_serpent_ward_lua_instic:IsStunDebuff()
	return false
end

function modifier_shadow_shaman_mass_serpent_ward_lua_instic:RemoveOnDeath()
	return false
end

function modifier_shadow_shaman_mass_serpent_ward_lua_instic:DestroyOnExpire()
	return false
end

function modifier_shadow_shaman_mass_serpent_ward_lua_instic:DeclareFunctions()
	return {
		-- MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
end

-- function modifier_shadow_shaman_mass_serpent_ward_lua_instic:CustomOnAbilityFullyCast(data)
-- 	if data.unit == self:GetParent() and self:GetParent():HasShard() then
-- 		if data.ability:GetAbilityName() == "shadow_shaman_shackles" or data.ability:GetAbilityName() == "shadow_shaman_shackles_30lvl" then
-- 			local pos = data.target:GetAbsOrigin()
-- 			local t = {}
-- 			table.insert(t, self:GetAbility():CreateWard(pos + Vector(100,0,0), data.ability:GetChannelTime() + 2.5))
-- 			table.insert(t, self:GetAbility():CreateWard(pos + Vector(0,100,0), data.ability:GetChannelTime() + 2.5))
-- 			table.insert(t, self:GetAbility():CreateWard(pos + Vector(-100,0,0), data.ability:GetChannelTime() + 2.5))
-- 			table.insert(t, self:GetAbility():CreateWard(pos + Vector(0,-100,0), data.ability:GetChannelTime() + 2.5))
-- 			Timers:CreateTimer(FrameTime(),function()
-- 				if self:GetParent():IsChanneling() then
-- 					return FrameTime()
-- 				end
-- 				for _,unit in pairs(t) do
-- 					local mod = unit:FindModifierByName("modifier_kill")
-- 					if mod then
-- 						mod:SetDuration(2.5, true)
-- 					end
-- 				end
-- 			end)
-- 		end
-- 	end
-- end

LinkLuaModifier("modifier_shadow_shaman_mass_serpent_ward_lua", "heroes/shadow_shaman/shadow_shaman_mass_serpent_ward_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_shadow_shaman_mass_serpent_ward_lua_instic", "heroes/shadow_shaman/shadow_shaman_mass_serpent_ward_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_shadow_shaman_ether_shock_30lvl", "heroes/shadow_shaman/shadow_shaman_mass_serpent_ward_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_shadow_shaman_ether_shock_30lvl_buff", "heroes/shadow_shaman/shadow_shaman_mass_serpent_ward_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_shadow_shaman_shackles_30lvl", "heroes/shadow_shaman/shadow_shaman_mass_serpent_ward_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_shadow_shaman_shackles_30lvl_buff", "heroes/shadow_shaman/shadow_shaman_mass_serpent_ward_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_shadow_shaman_voodoo_30lvl", "heroes/shadow_shaman/shadow_shaman_mass_serpent_ward_lua", LUA_MODIFIER_MOTION_NONE)

modifier_shadow_shaman_mass_serpent_ward_lua = class({})
--Classifications template
function modifier_shadow_shaman_mass_serpent_ward_lua:IsHidden()
	return true
end

function modifier_shadow_shaman_mass_serpent_ward_lua:IsDebuff()
	return false
end

function modifier_shadow_shaman_mass_serpent_ward_lua:IsPurgable()
	return false
end

function modifier_shadow_shaman_mass_serpent_ward_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_shadow_shaman_mass_serpent_ward_lua:IsStunDebuff()
	return false
end

function modifier_shadow_shaman_mass_serpent_ward_lua:RemoveOnDeath()
	return false
end

function modifier_shadow_shaman_mass_serpent_ward_lua:DestroyOnExpire()
	return false
end

function modifier_shadow_shaman_mass_serpent_ward_lua:OnCreated()
	if not IsServer() then
		return
	end
	if self:GetAbility():bIsUpgraded() then
		self:SetStackCount(self:GetCaster():GetDisplayAttackSpeed() - 100)
	end
	self.bonus_attack_range = self:GetAbility():GetSpecialValueFor("bonus_attack_range")
end

function modifier_shadow_shaman_mass_serpent_ward_lua:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS
	}
end

function modifier_shadow_shaman_mass_serpent_ward_lua:CustomOnAttack(data)
	if data.attacker == self:GetParent() and not data.no_attack_cooldown then
		if self:GetAbility():GetSpecialValueFor("bonus_attack_targets") > 0 then
			local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self:GetParent():Script_GetAttackRange(), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
			for _,unit in pairs(units) do
				if unit ~= data.target then
					self:GetParent():PerformAttack(unit, true, true, true, false, true, false, false)
					break
				end
			end
		end
	end
end

function modifier_shadow_shaman_mass_serpent_ward_lua:GetModifierAttackSpeedBonus_Constant()
	return self:GetStackCount()
end

function modifier_shadow_shaman_mass_serpent_ward_lua:GetModifierAttackRangeBonus()
	return self.bonus_attack_range
end

modifier_shadow_shaman_ether_shock_30lvl = class({})
--Classifications template
function modifier_shadow_shaman_ether_shock_30lvl:IsHidden()
	return true
end

function modifier_shadow_shaman_ether_shock_30lvl:IsDebuff()
	return false
end

function modifier_shadow_shaman_ether_shock_30lvl:IsPurgable()
	return false
end

function modifier_shadow_shaman_ether_shock_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_shadow_shaman_ether_shock_30lvl:IsStunDebuff()
	return false
end

function modifier_shadow_shaman_ether_shock_30lvl:RemoveOnDeath()
	return false
end

function modifier_shadow_shaman_ether_shock_30lvl:DestroyOnExpire()
	return false
end

function modifier_shadow_shaman_ether_shock_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
end

function modifier_shadow_shaman_ether_shock_30lvl:CustomOnAbilityFullyCast(data)
	if data.ability == self:GetAbility() then
		self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_shadow_shaman_ether_shock_30lvl_buff", {duration = 10})
	end
end

modifier_shadow_shaman_ether_shock_30lvl_buff = class({})
--Classifications template
function modifier_shadow_shaman_ether_shock_30lvl_buff:IsHidden()
	return false
end

function modifier_shadow_shaman_ether_shock_30lvl_buff:IsDebuff()
	return false
end

function modifier_shadow_shaman_ether_shock_30lvl_buff:IsPurgable()
	return false
end

function modifier_shadow_shaman_ether_shock_30lvl_buff:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_shadow_shaman_ether_shock_30lvl_buff:IsStunDebuff()
	return false
end

function modifier_shadow_shaman_ether_shock_30lvl_buff:RemoveOnDeath()
	return true
end

function modifier_shadow_shaman_ether_shock_30lvl_buff:DestroyOnExpire()
	return true
end

function modifier_shadow_shaman_ether_shock_30lvl_buff:OnCreated()
	if not IsServer() then
		return
	end
	self:SetStackCount(1)
end

function modifier_shadow_shaman_ether_shock_30lvl_buff:OnRefresh()
	if not IsServer() then
		return
	end
	self:SetStackCount(min(self:GetStackCount() + 1, 10))
end

function modifier_shadow_shaman_ether_shock_30lvl_buff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE
	}
end

function modifier_shadow_shaman_ether_shock_30lvl_buff:GetModifierSpellAmplify_Percentage()
	return self:GetStackCount() * self:GetAbility():GetSpecialValueFor("magical_damage_pct")
end

modifier_shadow_shaman_shackles_30lvl = class({})
--Classifications template
function modifier_shadow_shaman_shackles_30lvl:IsHidden()
	return true
end

function modifier_shadow_shaman_shackles_30lvl:IsDebuff()
	return false
end

function modifier_shadow_shaman_shackles_30lvl:IsPurgable()
	return false
end

function modifier_shadow_shaman_shackles_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_shadow_shaman_shackles_30lvl:IsStunDebuff()
	return false
end

function modifier_shadow_shaman_shackles_30lvl:RemoveOnDeath()
	return false
end

function modifier_shadow_shaman_shackles_30lvl:DestroyOnExpire()
	return false
end

function modifier_shadow_shaman_shackles_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
end

function modifier_shadow_shaman_shackles_30lvl:CustomOnAbilityFullyCast(data)
	if data.ability == self:GetAbility() then
		self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_shadow_shaman_shackles_30lvl_buff", {duration = 1.5})
	end
end

modifier_shadow_shaman_shackles_30lvl_buff = class({})
--Classifications template
function modifier_shadow_shaman_shackles_30lvl_buff:IsHidden()
	return false
end

function modifier_shadow_shaman_shackles_30lvl_buff:IsDebuff()
	return false
end

function modifier_shadow_shaman_shackles_30lvl_buff:IsPurgable()
	return false
end

function modifier_shadow_shaman_shackles_30lvl_buff:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_shadow_shaman_shackles_30lvl_buff:IsStunDebuff()
	return false
end

function modifier_shadow_shaman_shackles_30lvl_buff:RemoveOnDeath()
	return true
end

function modifier_shadow_shaman_shackles_30lvl_buff:DestroyOnExpire()
	return true
end

function modifier_shadow_shaman_shackles_30lvl_buff:CheckState()
	return {
		[MODIFIER_STATE_ATTACK_IMMUNE] = true,
		[MODIFIER_STATE_UNTARGETABLE] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true
	}
end

function modifier_shadow_shaman_shackles_30lvl_buff:GetEffectName()
	return "particles/units/heroes/hero_dark_willow/dark_willow_shadow_realm.vpcf"
end

function modifier_shadow_shaman_shackles_30lvl_buff:GetStatusEffectName()
	return "particles/status_fx/status_effect_dark_willow_shadow_realm.vpcf"
end

function modifier_shadow_shaman_shackles_30lvl_buff:StatusEffectPriority()
	return 10
end

modifier_shadow_shaman_voodoo_30lvl = class({})
--Classifications template
function modifier_shadow_shaman_voodoo_30lvl:IsHidden()
	return true
end

function modifier_shadow_shaman_voodoo_30lvl:IsDebuff()
	return false
end

function modifier_shadow_shaman_voodoo_30lvl:IsPurgable()
	return false
end

function modifier_shadow_shaman_voodoo_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_shadow_shaman_voodoo_30lvl:IsStunDebuff()
	return false
end

function modifier_shadow_shaman_voodoo_30lvl:RemoveOnDeath()
	return false
end

function modifier_shadow_shaman_voodoo_30lvl:DestroyOnExpire()
	return false
end

function modifier_shadow_shaman_voodoo_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
end

function modifier_shadow_shaman_voodoo_30lvl:CustomOnAbilityFullyCast(data)
	if self:GetAbility() == data.ability and data.target and data.target:HasModifier("modifier_shadow_shaman_voodoo") then
		ApplyDamage({
			victim = data.target,
			attacker = self:GetParent(),
			ability = self:GetAbility(),
			damage = self:GetParent():GetHealth(),
			damage_type = DAMAGE_TYPE_PURE,	
			damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL,	
		})
	end
end