LinkLuaModifier( "modifier_ursa_overpower_lua", "heroes/ursa/ursa_overpower_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ursa_enrage_30lvl", "heroes/ursa/ursa_overpower_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ursa_fury_swipes_30lvl", "heroes/ursa/ursa_overpower_lua.lua", LUA_MODIFIER_MOTION_NONE )

ursa_overpower_lua = class({})

function ursa_overpower_lua:OnAbilityUpgrade(hUpgradeAbility)
	if not self.ursa_fury_swipes_30lvl and hUpgradeAbility:GetAbilityName() == "ursa_fury_swipes" and hUpgradeAbility:bIsUpgraded() then
		self.ursa_fury_swipes_30lvl = true
		local abi = self:GetCaster():AddAbility("ursa_fury_swipes_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("ursa_fury_swipes", "ursa_fury_swipes_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_ursa_fury_swipes_30lvl", {})
		
	end
	if not self.ursa_enrage_30lvl and hUpgradeAbility:GetAbilityName() == "ursa_enrage" and hUpgradeAbility:bIsUpgraded() then
		self.ursa_enrage_30lvl = true
		local abi = self:GetCaster():AddAbility("ursa_enrage_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("ursa_enrage", "ursa_enrage_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_ursa_enrage_30lvl", {})
	end
	if self.ursa_enrage_30lvl and hUpgradeAbility:GetAbilityName() == "ursa_enrage_30lvl" then
		local abi = self:GetCaster():FindAbilityByName("ursa_enrage")
		if abi then
			abi:SetLevel(hUpgradeAbility:GetLevel())
		end
	end
end

function ursa_overpower_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "ursa_overpower_30lvl"
    end
    return "ursa_overpower"
end

function ursa_overpower_lua:GetBehavior()
	if self:bIsUpgraded() then
		return DOTA_ABILITY_BEHAVIOR_PASSIVE
	end
	return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_IGNORE_BACKSWING
end

function ursa_overpower_lua:GetIntrinsicModifierName()
	if self:bIsUpgraded() then
		return "modifier_ursa_overpower_lua"
	end
end

function ursa_overpower_lua:OnUpgrade()
	if self:bIsUpgraded() then
		self:RefreshIntrinsicModifier()
	end
end

function ursa_overpower_lua:OnSpellStart()
	EmitSoundOn("Hero_Ursa.Overpower", self:GetCaster())
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_ursa_overpower_lua", {duration = self:GetDuration()})
end

modifier_ursa_overpower_lua = class({})
--Classifications template
function modifier_ursa_overpower_lua:IsHidden()
	return false
end

function modifier_ursa_overpower_lua:IsDebuff()
	return false
end

function modifier_ursa_overpower_lua:IsPurgable()
	return not self:GetAbility():bIsUpgraded()
end

function modifier_ursa_overpower_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_ursa_overpower_lua:IsStunDebuff()
	return false
end

function modifier_ursa_overpower_lua:RemoveOnDeath()
	return not self:GetAbility():bIsUpgraded()
end

function modifier_ursa_overpower_lua:DestroyOnExpire()
	return not self:GetAbility():bIsUpgraded()
end

function modifier_ursa_overpower_lua:OnCreated()
	if not IsServer() then
		return
	end
	self.mod = self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_vindicators_axe", {})
	if self:GetAbility():bIsUpgraded() then
		return
	end
	self:SetStackCount(self:GetAbility():GetSpecialValueFor("max_attacks"))
end

function modifier_ursa_overpower_lua:OnRefresh()
	if not IsServer() then
		return
	end
	self:SetStackCount(self:GetAbility():GetSpecialValueFor("max_attacks"))
end

function modifier_ursa_overpower_lua:OnDestroy()
	if not IsServer() then
		return
	end
	if self.mod then
		self.mod:Destroy()
	end
end

function modifier_ursa_overpower_lua:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

function modifier_ursa_overpower_lua:GetModifierAttackSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("attack_speed_bonus_pct")
end

function modifier_ursa_overpower_lua:CustomOnAttack(data)
	if data.attacker == self:GetParent() then
		if self:GetAbility():bIsUpgraded() then
			return
		end
		self:DecrementStackCount()
		if self:GetStackCount() <= 0 then
			self:Destroy()
		end
	end
end

modifier_ursa_enrage_30lvl = class({})
--Classifications template
function modifier_ursa_enrage_30lvl:IsHidden()
	return true
end

function modifier_ursa_enrage_30lvl:IsDebuff()
	return false
end

function modifier_ursa_enrage_30lvl:IsPurgable()
	return false
end

function modifier_ursa_enrage_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_ursa_enrage_30lvl:IsStunDebuff()
	return false
end

function modifier_ursa_enrage_30lvl:RemoveOnDeath()
	return false
end

function modifier_ursa_enrage_30lvl:DestroyOnExpire()
	return false
end

function modifier_ursa_enrage_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ABILITY_EXECUTED 
	}
end

function modifier_ursa_enrage_30lvl:CustomOnAbilityExecuted(data)
	if data.ability == self:GetAbility() then
		if self:GetParent():IsAlive() then return end

		local position = self:GetParent():GetAbsOrigin()
		self:GetParent():RespawnHero(false, false)
		self:GetParent():SetAbsOrigin(position)
		self:GetParent():RemoveModifierByName("modifier_fountain_invulnerability")
	end
end

modifier_ursa_fury_swipes_30lvl = class({})
--Classifications template
function modifier_ursa_fury_swipes_30lvl:IsHidden()
	return true
end

function modifier_ursa_fury_swipes_30lvl:IsDebuff()
	return false
end

function modifier_ursa_fury_swipes_30lvl:IsPurgable()
	return false
end

function modifier_ursa_fury_swipes_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_ursa_fury_swipes_30lvl:IsStunDebuff()
	return false
end

function modifier_ursa_fury_swipes_30lvl:RemoveOnDeath()
	return false
end

function modifier_ursa_fury_swipes_30lvl:DestroyOnExpire()
	return false
end

function modifier_ursa_fury_swipes_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE 
	}
end

function modifier_ursa_fury_swipes_30lvl:CustomOnTakeDamage(data)
	if data.attacker == self:GetParent() and data.unit:GetTeamNumber() ~= self:GetParent():GetTeamNumber() and not data.no_attack_cooldown then
		if not (data.unit:IsHero() or data.unit:IsCreep()) then return end 
		local parent = self:GetParent()
		local fury_swipes = parent:FindAbilityByName("ursa_fury_swipes")
		if not data.unit:HasModifier("modifier_ursa_fury_swipes_damage_increase") then
			fury_swipes_modifier = data.unit:AddNewModifier(parent, fury_swipes, "modifier_ursa_fury_swipes_damage_increase", {duration = fury_swipes_duration*(1 - data.unit:GetStatusResistance())})
		else
			fury_swipes_modifier = data.unit:FindModifierByName("modifier_ursa_fury_swipes_damage_increase")
		end
		fury_swipes_modifier:SetStackCount(fury_swipes_modifier:GetStackCount() + 3)
	end
end