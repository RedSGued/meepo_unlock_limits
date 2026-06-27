LinkLuaModifier( "modifier_bane_fiends_grip_lua", "heroes/bane/bane_fiends_grip_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_bane_fiends_grip_lua_30lvl", "heroes/bane/bane_fiends_grip_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_bane_fiends_grip_lua_channel", "heroes/bane/bane_fiends_grip_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bane_fiends_grip_lua_channel_visual", "heroes/bane/bane_fiends_grip_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bane_nightmare_30lvl", "heroes/bane/bane_fiends_grip_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bane_nightmare_30lvl_checker", "heroes/bane/bane_fiends_grip_lua.lua", LUA_MODIFIER_MOTION_NONE)

bane_fiends_grip_lua = class({})

function bane_fiends_grip_lua:Spawn()
	if not IsServer() then
		return
	end
	Timers:CreateTimer(0.1,function()
		local abi = self:GetCaster():FindAbilityByName("bane_nightmare")
		self:GetCaster():AddNewModifier(self:GetCaster(), abi, "modifier_bane_nightmare_30lvl", {})
	end)
end

function bane_fiends_grip_lua:OnAbilityUpgrade(hUpgradeAbility)
	if not self.bane_nightmare_30lvl and hUpgradeAbility:GetAbilityName() == "bane_nightmare" and hUpgradeAbility:bIsUpgraded() then
		self.bane_nightmare_30lvl = true
		local abi = self:GetCaster():AddAbility("bane_nightmare_30lvl")
		self:GetCaster():SwapAbilities("bane_nightmare", "bane_nightmare_30lvl", false, true)
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():RemoveModifierByName("modifier_bane_nightmare_30lvl")
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_bane_nightmare_30lvl", {})
		self:GetCaster():RemoveAbility(hUpgradeAbility:GetAbilityName())
	end
	-- if not self.alchemist_corrosive_weaponry_30lvl and hUpgradeAbility:GetAbilityName() == "alchemist_corrosive_weaponry" and hUpgradeAbility:bIsUpgraded() then
	-- 	self.alchemist_corrosive_weaponry_30lvl = true
	-- 	local abi = self:GetCaster():AddAbility("alchemist_corrosive_weaponry_30lvl")
	-- 	abi:SetLevel(hUpgradeAbility:GetLevel())
	-- 	abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
	-- 	self:GetCaster():SwapAbilities("alchemist_corrosive_weaponry", "alchemist_corrosive_weaponry_30lvl", false, true)
	-- end
end

function bane_fiends_grip_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "bane_fiends_grip_30lvl"
    end
    return "bane_fiends_grip"
end

function bane_fiends_grip_lua:GetChannelTime()
	return self:GetCaster():GetModifierStackCount("modifier_bane_fiends_grip_lua_channel_visual", self:GetCaster()) / 100
end

function bane_fiends_grip_lua:OnAbilityPhaseStart()
	local mod = self:GetCaster():FindModifierByName("modifier_bane_fiends_grip_lua_channel_visual")
	if mod then
		mod:SetStackCount(self:GetSpecialValueFor("AbilityChannelTime") * (1 - self:GetCursorTarget():GetStatusResistance()) * 100)
	end
	return true
end

function bane_fiends_grip_lua:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	if target:TriggerSpellAbsorb(self) then return end
	local duration = self:GetSpecialValueFor("AbilityChannelTime") * (1 - target:GetStatusResistance())
	local mod = caster:AddNewModifier(caster, self, "modifier_bane_fiends_grip_lua_channel", {duration = duration})
	mod.main_mod = target:AddNewModifier(caster, self, "modifier_bane_fiends_grip_lua", {duration = duration})

	if self:bIsUpgraded() then
		local mod = target:AddNewModifier(caster, self, "modifier_bane_fiends_grip_lua_30lvl", {duration = duration + 8, target = target:entindex()})
		mod.ms = target:GetMoveSpeedModifier(target:GetBaseMoveSpeed(), true)
		mod.as = target:GetDisplayAttackSpeed()
		mod.damage = target:GetAverageTrueAttackDamage(nil)
		mod.spell_amp = target:GetSpellAmplification(false) * 100
		mod:OnRefresh()

		local mod = caster:AddNewModifier(caster, self, "modifier_bane_fiends_grip_lua_30lvl", {duration = duration + 8, target = target:entindex()})
		mod.ms = target:GetMoveSpeedModifier(target:GetBaseMoveSpeed(), true)
		mod.as = target:GetDisplayAttackSpeed()
		mod.damage = target:GetAverageTrueAttackDamage(nil)
		mod.spell_amp = target:GetSpellAmplification(false) * 100
		mod:OnRefresh()
	end
	if self:GetCaster():HasScepter() then
		self.illusions = CreateIllusions(self:GetCaster(), self:GetCaster(), 
		{ 
			duration = duration, 
			outgoing_damage = 0, 
			incoming_damage = self:GetSpecialValueFor("scepter_incoming_illusion_damage") 
		}, 
		2, 0, false, true)

		FindClearSpaceForUnit(self.illusions[1], caster:GetLeftVector() * 300 + caster:GetAbsOrigin(), false)
		self.illusions[1]:SetForwardVector((self.illusions[1]:GetAbsOrigin() - target:GetAbsOrigin()):Normalized() * -1)
		local mod = self.illusions[1]:AddNewModifier(self.illusions[1], self, "modifier_bane_fiends_grip_lua_channel", {duration = duration})
		mod.main_mod = target:AddNewModifier(self.illusions[1], self, "modifier_bane_fiends_grip_lua", {duration = duration})

		FindClearSpaceForUnit(self.illusions[2], caster:GetLeftVector() * -300 + caster:GetAbsOrigin(), false)
		self.illusions[2]:SetForwardVector((self.illusions[2]:GetAbsOrigin() - target:GetAbsOrigin()):Normalized() * -1)
		local mod = self.illusions[2]:AddNewModifier(self.illusions[2], self, "modifier_bane_fiends_grip_lua_channel", {duration = duration})
		mod.main_mod = target:AddNewModifier(self.illusions[2], self, "modifier_bane_fiends_grip_lua", {duration = duration})
	end
end

function bane_fiends_grip_lua:OnChannelFinish(bInterrupt)
	self:GetCaster():RemoveModifierByName("modifier_bane_fiends_grip_lua_channel")
	if self.mod and not self.mod:IsNull() and not self:GetCaster():HasScepter() then
		self.mod:Destroy()
	end
end

function bane_fiends_grip_lua:GetIntrinsicModifierName()
	return "modifier_bane_fiends_grip_lua_channel_visual"
end

modifier_bane_fiends_grip_lua_channel_visual = class({})
--Classifications template
function modifier_bane_fiends_grip_lua_channel_visual:IsHidden()
	return true
end

function modifier_bane_fiends_grip_lua_channel_visual:IsDebuff()
	return false
end

function modifier_bane_fiends_grip_lua_channel_visual:IsPurgable()
	return false
end

function modifier_bane_fiends_grip_lua_channel_visual:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_bane_fiends_grip_lua_channel_visual:IsStunDebuff()
	return false
end

function modifier_bane_fiends_grip_lua_channel_visual:RemoveOnDeath()
	return false
end

function modifier_bane_fiends_grip_lua_channel_visual:DestroyOnExpire()
	return false
end

modifier_bane_fiends_grip_lua_channel = class({})
--Classifications template
function modifier_bane_fiends_grip_lua_channel:IsHidden()
	return true
end

function modifier_bane_fiends_grip_lua_channel:IsDebuff()
	return false
end

function modifier_bane_fiends_grip_lua_channel:IsPurgable()
	return false
end

function modifier_bane_fiends_grip_lua_channel:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_bane_fiends_grip_lua_channel:IsStunDebuff()
	return false
end

function modifier_bane_fiends_grip_lua_channel:RemoveOnDeath()
	return true
end

function modifier_bane_fiends_grip_lua_channel:DestroyOnExpire()
	return true
end

function modifier_bane_fiends_grip_lua_channel:OnCreated()
	if not IsServer() then
		return
	end
	EmitSoundOn("Hero_Bane.FiendsGrip.Cast", self:GetParent())
	if self:GetParent():IsIllusion() then
		self:StartIntervalThink(FrameTime())
	end
end

function modifier_bane_fiends_grip_lua_channel:OnIntervalThink()
	if self:GetParent():IsStunned() or self:GetParent():IsHexed() or self:GetParent():IsSilenced() then
		self:Destroy()
	end
end

function modifier_bane_fiends_grip_lua_channel:OnDestroy()
	if not IsServer() then
		return
	end
	StopSoundOn("Hero_Bane.FiendsGrip.Cast", self:GetParent())
	if self.main_mod and not self.main_mod:IsNull() then
		self.main_mod:Destroy()
	end
	if self:GetParent():IsIllusion() then
		self:GetParent():ForceKill(false)
	end
end

function modifier_bane_fiends_grip_lua_channel:CheckState()
	if self:GetParent():IsIllusion() and IsServer() then
		return {
			[MODIFIER_STATE_COMMAND_RESTRICTED] = true,
			[MODIFIER_STATE_ROOTED] = true,
			[MODIFIER_STATE_DISARMED] = true
		}
	end
end

function modifier_bane_fiends_grip_lua_channel:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION
	}
end

function modifier_bane_fiends_grip_lua_channel:GetOverrideAnimation()
	return ACT_DOTA_CHANNEL_ABILITY_4
end

modifier_bane_fiends_grip_lua = class({})
--Classifications template
function modifier_bane_fiends_grip_lua:IsHidden()
	return false
end

function modifier_bane_fiends_grip_lua:IsDebuff()
	return true
end

function modifier_bane_fiends_grip_lua:IsPurgable()
	return false
end

function modifier_bane_fiends_grip_lua:IsPurgeException()
	return true
end

-- Optional Classifications
function modifier_bane_fiends_grip_lua:IsStunDebuff()
	return true
end

function modifier_bane_fiends_grip_lua:RemoveOnDeath()
	return true
end

function modifier_bane_fiends_grip_lua:DestroyOnExpire()
	return true
end

function modifier_bane_fiends_grip_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_bane_fiends_grip_lua:OnCreated()
	self.damage = self:GetAbility():GetSpecialValueFor("fiend_grip_damage")
	self.drain = self:GetAbility():GetSpecialValueFor("fiend_grip_mana_drain") / 100 / 2 --sync ticks
	self.tick = self:GetAbility():GetSpecialValueFor("fiend_grip_tick_interval")
	if not IsServer() then
		return
	end
	EmitSoundOn("Hero_Bane.FiendsGrip", self:GetParent())
	self:GetParent().last_grip_damage_time = GameRules:GetDOTATime(true, false)
	self:StartIntervalThink(self.tick)
end

function modifier_bane_fiends_grip_lua:OnRefresh()
	self:OnCreated()
end

function modifier_bane_fiends_grip_lua:OnIntervalThink()
	if self:GetParent().last_grip_damage_time + self.tick < GameRules:GetDOTATime(true, false) then
		return
	end
	self:GetParent().last_grip_damage_time = GameRules:GetDOTATime(true, false)
	local damage = ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = self.damage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = DOTA_DAMAGE_FLAG_NONE,
		ability = self:GetAbility()
	})
	local drain = self.drain * self:GetParent():GetMaxMana()
	self:GetParent():Script_ReduceMana(drain, self:GetAbility())
	self:GetCaster():GiveMana(drain)
end

function modifier_bane_fiends_grip_lua:OnDestroy()
	if not IsServer() then
		return
	end
	StopSoundOn("Hero_Bane.FiendsGrip", self:GetParent())
	if not self:GetCaster():IsIllusion() then
		self:GetCaster():InterruptChannel()
	else
		self:GetCaster():RemoveModifierByName("modifier_bane_fiends_grip_lua_channel")
	end
end

function modifier_bane_fiends_grip_lua:GetEffectName()
	return "particles/units/heroes/hero_bane/bane_fiends_grip.vpcf"
end

function modifier_bane_fiends_grip_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION	
	}
end

function modifier_bane_fiends_grip_lua:GetOverrideAnimation()
	return ACT_DOTA_FLAIL
end

function modifier_bane_fiends_grip_lua:CheckState()
	return {
		[MODIFIER_STATE_STUNNED] = true
	}
end

modifier_bane_fiends_grip_lua_30lvl = class({})
--Classifications template
function modifier_bane_fiends_grip_lua_30lvl:IsHidden()
	return false
end

function modifier_bane_fiends_grip_lua_30lvl:IsDebuff()
	return self.IsEnemy
end

function modifier_bane_fiends_grip_lua_30lvl:IsPurgable()
	return false
end

function modifier_bane_fiends_grip_lua_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_bane_fiends_grip_lua_30lvl:IsStunDebuff()
	return false
end

function modifier_bane_fiends_grip_lua_30lvl:RemoveOnDeath()
	return true
end

function modifier_bane_fiends_grip_lua_30lvl:DestroyOnExpire()
	return true
end

function modifier_bane_fiends_grip_lua_30lvl:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_bane_fiends_grip_lua_30lvl:OnCreated(data)
	self.IsEnemy = self:GetCaster():GetTeamNumber() ~= self:GetParent():GetTeamNumber() 
	self:SetHasCustomTransmitterData( true )
	if not IsServer() then
		return
	end
	self.target = EntIndexToHScript(data.target)
end

function modifier_bane_fiends_grip_lua_30lvl:OnRefresh()
	if not IsServer() then
		return
	end
	self:SendBuffRefreshToClients()
	self:StartIntervalThink(FrameTime())
end

function modifier_bane_fiends_grip_lua_30lvl:OnIntervalThink()
	if self.target:HasModifier("modifier_bane_fiends_grip_lua") then
		self:SetStackCount(min(self:GetElapsedTime() / 5 * 100, 100))
	end
end

function modifier_bane_fiends_grip_lua_30lvl:AddCustomTransmitterData()
	return {
		ms = self.ms,
		as = self.as,
		damage = self.damage,
		spell_amp = self.spell_amp,
	}
end

function modifier_bane_fiends_grip_lua_30lvl:HandleCustomTransmitterData( data )
	self.ms = data.ms
	self.as = data.as
	self.damage = data.damage
	self.spell_amp = data.spell_amp
end

function modifier_bane_fiends_grip_lua_30lvl:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_BASEATTACK_BONUSDAMAGE,
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE
	}
end

function modifier_bane_fiends_grip_lua_30lvl:GetModifierMoveSpeedBonus_Constant()
	if self.ms then
		if self.IsEnemy then
			return self.ms * self:GetStackCount() / -100
		else
			return self.ms * self:GetStackCount() / 100
		end
	end
end

function modifier_bane_fiends_grip_lua_30lvl:GetModifierAttackSpeedBonus_Constant()
	if self.as then
		if self.IsEnemy then
			return self.as * self:GetStackCount() / -100
		else
			return self.as * self:GetStackCount() / 100
		end
	end
end

function modifier_bane_fiends_grip_lua_30lvl:GetModifierBaseAttack_BonusDamage()
	if self.damage then
		if self.IsEnemy then
			return self.damage * self:GetStackCount() / -100
		else
			return self.damage * self:GetStackCount() / 100
		end
	end
end

function modifier_bane_fiends_grip_lua_30lvl:GetModifierSpellAmplify_Percentage()
	if self.spell_amp then
		if self.IsEnemy then
			return self.spell_amp * self:GetStackCount() / -100
		else
			return self.spell_amp * self:GetStackCount() / 100
		end
	end
end

modifier_bane_nightmare_30lvl = class({})
--Classifications template
function modifier_bane_nightmare_30lvl:IsHidden()
	return true
end

function modifier_bane_nightmare_30lvl:IsDebuff()
	return false
end

function modifier_bane_nightmare_30lvl:IsPurgable()
	return false
end

function modifier_bane_nightmare_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_bane_nightmare_30lvl:IsStunDebuff()
	return false
end

function modifier_bane_nightmare_30lvl:RemoveOnDeath()
	return false
end

function modifier_bane_nightmare_30lvl:DestroyOnExpire()
	return false
end

function modifier_bane_nightmare_30lvl:DeclareFunctions()
	return 
    {
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
	}
end

function modifier_bane_nightmare_30lvl:OnCreated()
    if not IsServer() then return end
    MeepoBossMode:AddedOrdersModifier(self)
end

function modifier_bane_nightmare_30lvl:OnOrder(event)
	if event.unit == self:GetParent() and event.ability and event.ability:GetAbilityName() == "bane_nightmare_end" then
		if self.mod and not self.mod:IsNull() then
			self.mod:Destroy()
		end
	end
end

function modifier_bane_nightmare_30lvl:CustomOnAbilityFullyCast(data)
	if data.ability == self:GetAbility() then
		Timers:CreateTimer(FrameTime(), function()
			if data.target:IsInvulnerable() then return FrameTime() end
			self.mod = data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_bane_nightmare_30lvl_checker", {})
		end)
		if self:GetAbility():GetAbilityName() == "bane_nightmare_30lvl" then
			self:GetParent():SwapAbilities("bane_nightmare_end", self:GetAbility():GetAbilityName(), true, false)
		end
		local abi = self:GetCaster():FindAbilityByName("bane_nightmare_end")
		if abi then
			abi:StartCooldown(1)
		end
	end
end

modifier_bane_nightmare_30lvl_checker = class({})
--Classifications template
function modifier_bane_nightmare_30lvl_checker:IsHidden()
	return true
end

function modifier_bane_nightmare_30lvl_checker:IsDebuff()
	return false
end

function modifier_bane_nightmare_30lvl_checker:IsPurgable()
	return false
end

function modifier_bane_nightmare_30lvl_checker:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_bane_nightmare_30lvl_checker:IsStunDebuff()
	return false
end

function modifier_bane_nightmare_30lvl_checker:RemoveOnDeath()
	return true
end

function modifier_bane_nightmare_30lvl_checker:DestroyOnExpire()
	return true
end

function modifier_bane_nightmare_30lvl_checker:OnCreated()
	if not IsServer() then
		return
	end
	if self:GetAbility():bIsUpgraded() then
		self:StartIntervalThink(1)
	end
end

function modifier_bane_nightmare_30lvl_checker:OnIntervalThink()
	if self:GetParent():HasModifier("modifier_bane_nightmare") then
		if self:GetParent():GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
			self:GetCaster():PerformAttack(self:GetParent(), true, true, true, true, false, false, false)
		end
	else
		self:Destroy()
	end
end

function modifier_bane_nightmare_30lvl_checker:OnDestroy()
	if not IsServer() then
		return
	end
	self:GetParent():RemoveModifierByName("modifier_bane_nightmare")
	if self:GetAbility():GetAbilityName() == "bane_nightmare_30lvl" then
		self:GetCaster():SwapAbilities("bane_nightmare_end", self:GetAbility():GetAbilityName(), false, true)
	end
end