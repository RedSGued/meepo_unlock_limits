meepo_30_level_tracker = class({})
meepo_30_level_tracker.meepo_earthbind = meepo_30_level_tracker.meepo_earthbind or false
meepo_30_level_tracker.meepo_poof = meepo_30_level_tracker.meepo_poof or false
meepo_30_level_tracker.meepo_ransack = meepo_30_level_tracker.meepo_ransack or false
meepo_30_level_tracker.meepo_divided_we_stand = meepo_30_level_tracker.meepo_divided_we_stand or false
meepo_30_level_tracker.clones = {}

function meepo_30_level_tracker:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "meepo_divided_we_stand_30lvl"
    end
    return "meepo_divided_we_stand"
end

function meepo_30_level_tracker:Spawn()
	if not IsServer() then
		return
	end
end

function meepo_30_level_tracker:OnAbilityUpgrade(hUpgradeAbility)
	if self:GetCaster().IsClone and self:GetCaster():IsClone() then
		return
	end
	if hUpgradeAbility == self then
		local abi = self:GetCaster():FindAbilityByName("meepo_divided_we_stand")
		if abi then
			abi:SetLevel(self:GetLevel())
		end
		self.clones = Entities:FindAllByClassname("npc_dota_hero_meepo")
	end
	if not self.meepo_earthbind and hUpgradeAbility:GetAbilityName() == "meepo_earthbind" and hUpgradeAbility:bIsUpgraded() then
		self.meepo_earthbind = true
		self:GetCaster().meepo_earthbind = true
		local abi = self:GetCaster():AddAbility("meepo_earthbind_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("meepo_earthbind", "meepo_earthbind_30lvl", false, true)
	elseif not self.meepo_poof and hUpgradeAbility:GetAbilityName() == "meepo_poof" and hUpgradeAbility:bIsUpgraded() then
		self.meepo_poof = true
		self:GetCaster().meepo_poof = true
		local abi = self:GetCaster():AddAbility("meepo_poof_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("meepo_poof", "meepo_poof_30lvl", false, true)
	elseif not self.meepo_ransack and hUpgradeAbility:GetAbilityName() == "meepo_ransack" and hUpgradeAbility:bIsUpgraded() then
		self.meepo_ransack = true
		self:GetCaster().meepo_ransack = true
		local abi = self:GetCaster():AddAbility("meepo_ransack_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("meepo_ransack", "meepo_ransack_30lvl", false, true)
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_meepo_ransack_30lvl", {})
	elseif hUpgradeAbility:GetAbilityName() == "meepo_divided_we_stand" then
		if hUpgradeAbility:bIsUpgraded() then
			self.meepo_divided_we_stand = true
		end
	end
	if not self.clones then
		self.clones = Entities:FindAllByClassname("npc_dota_hero_meepo")
	end
	if self.meepo_earthbind then
		local abi = self:GetCaster():FindAbilityByName("meepo_earthbind_30lvl")
		for _,unit in pairs(self.clones) do
			if unit and not unit.meepo_earthbind and not unit:IsNull() and unit:IsAlive() then
				unit.meepo_earthbind = true
				local abi = unit:AddAbility("meepo_earthbind_30lvl")
				abi:SetLevel(abi:GetLevel())
				unit:SwapAbilities("meepo_earthbind", "meepo_earthbind_30lvl", false, true)
			end
		end
	end
	if self.meepo_poof then
		local abi = self:GetCaster():FindAbilityByName("meepo_poof_30lvl")
		for _,unit in pairs(self.clones) do
			if unit and not unit.meepo_poof and not unit:IsNull() and unit:IsAlive() then
				unit.meepo_poof = true
				local abi = unit:AddAbility("meepo_poof_30lvl")
				abi:SetLevel(abi:GetLevel())
				unit:SwapAbilities("meepo_poof", "meepo_poof_30lvl", false, true)
			end
		end
	end
	if self.meepo_ransack then
		local abi = self:GetCaster():FindAbilityByName("meepo_ransack_30lvl")
		for _,unit in pairs(self.clones) do
			if unit and not unit.meepo_ransack and not unit:IsNull() and unit:IsAlive() then
				unit.meepo_ransack = true
				local abi = unit:AddAbility("meepo_ransack_30lvl")
				abi:SetLevel(abi:GetLevel())
				unit:SwapAbilities("meepo_ransack", "meepo_ransack_30lvl", false, true)
				unit:AddNewModifier(self:GetCaster(), self, "modifier_meepo_ransack_30lvl", {})
			end
		end
	end
end

function meepo_30_level_tracker:GetIntrinsicModifierName()
	if not _G.meepo_mod_applied then
		return "modifier_meepo_30_level_tracker"
	end
end

LinkLuaModifier("modifier_meepo_30_level_tracker", "heroes/meepo/meepo_30_level_tracker", LUA_MODIFIER_MOTION_NONE)

modifier_meepo_30_level_tracker = class({})
--Classifications template
function modifier_meepo_30_level_tracker:IsHidden()
	return true
end

function modifier_meepo_30_level_tracker:IsDebuff()
	return false
end

function modifier_meepo_30_level_tracker:IsPurgable()
	return false
end

function modifier_meepo_30_level_tracker:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_meepo_30_level_tracker:IsStunDebuff()
	return false
end

function modifier_meepo_30_level_tracker:RemoveOnDeath()
	return false
end

function modifier_meepo_30_level_tracker:DestroyOnExpire()
	return false
end

function modifier_meepo_30_level_tracker:OnCreated()
	if not IsServer() then
		return
	end
    MeepoBossMode:AddedOrdersModifier(self)
	Timers:CreateTimer(FrameTime(),function()
		print(self:GetParent():IsClone())
	end)
	_G.meepo_mod_applied = true
end

function modifier_meepo_30_level_tracker:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
		MODIFIER_EVENT_ON_MODIFIER_ADDED,
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
	}
end

function modifier_meepo_30_level_tracker:GetModifierIncomingDamage_Percentage(data)
	if data and FlagExist(data.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) then return end
	if self:GetAbility():bIsUpgraded() then
		ApplyDamage({
			victim = data.attacker,
			attacker = data.target,
			damage = data.damage * 0.15,
			damage_type = data.damage_type,
			damage_flags = DOTA_DAMAGE_FLAG_REFLECTION + DOTA_DAMAGE_FLAG_NO_DAMAGE_MULTIPLIERS + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL,
			ability = self:GetAbility()
		})
	end
end

function modifier_meepo_30_level_tracker:OnModifierAdded(data)
	if self:GetAbility().meepo_earthbind then
		if data.added_buff:GetCaster():GetUnitName() == "npc_dota_hero_meepo" then
			if data.added_buff:GetName() == "modifier_meepo_earthbind" then
				local ms = data.added_buff:GetParent():GetMoveSpeedModifier(data.added_buff:GetParent():GetBaseMoveSpeed(), true)
				for _,unit in pairs(self:GetAbility().clones) do
					if unit and not unit:IsNull() and unit:IsAlive() then
						local mod = unit:AddNewModifier(self:GetCaster(), self, "modifier_meepo_earthbind_30lvl", {duration = data.added_buff:GetRemainingTime(), ms = ms})
						mod:SetStackCount(ms)
					end
				end
			end
		end
	end
end

function modifier_meepo_30_level_tracker:OnOrder(data)
	if data.order_type ~= DOTA_UNIT_ORDER_CAST_TOGGLE_ALT and data.ability and data.ability:GetAbilityName() == "meepo_poof_30lvl" and data.ability:GetAltCastState() then
		local clones = Entities:FindAllByClassname("npc_dota_hero_meepo")
		if data.target then
			for _,clone in pairs(clones) do
				local abi = clone:FindAbilityByName("meepo_poof_30lvl")
				local pos = data.target:GetAbsOrigin()
				clone:CastAbilityOnPosition(pos, abi, -1)
				clone.poof_bkb = clone:AddNewModifier(clone, abi, "modifier_meepo_poof_30lvl", {duration = 1.5})
			end
		else
			for _,clone in pairs(clones) do
				if clone ~= data.unit then
					local abi = clone:FindAbilityByName("meepo_poof_30lvl")
					clone:CastAbilityOnPosition(data.new_pos, abi, -1)
					clone.poof_bkb = clone:AddNewModifier(clone, abi, "modifier_meepo_poof_30lvl", {duration = 1.5})
				end
			end
		end
	end
end

function modifier_meepo_30_level_tracker:CustomOnAbilityFullyCast(data)
	if data.ability:GetAbilityName() == "meepo_poof_30lvl" then
		if data.unit.poof_bkb then
			data.unit.poof_bkb:StartIntervalThink(-1)
		end
	end
end

LinkLuaModifier("modifier_meepo_poof_30lvl", "heroes/meepo/meepo_30_level_tracker", LUA_MODIFIER_MOTION_NONE)

modifier_meepo_poof_30lvl = class({})
--Classifications template
function modifier_meepo_poof_30lvl:GetTexture()
	return 'modifier_magicimmune'
end

function modifier_meepo_poof_30lvl:IsHidden()
	return false
end

function modifier_meepo_poof_30lvl:IsDebuff()
	return false
end

function modifier_meepo_poof_30lvl:IsPurgable()
	return false
end

function modifier_meepo_poof_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_meepo_poof_30lvl:IsStunDebuff()
	return false
end

function modifier_meepo_poof_30lvl:RemoveOnDeath()
	return false
end

function modifier_meepo_poof_30lvl:DestroyOnExpire()
	return true
end

function modifier_meepo_poof_30lvl:OnCreated(data)
	if not IsServer() then
		return
	end
	if not self.ability then
		self.ability = self:GetParent():FindAbilityByName("meepo_poof_30lvl")
	end
	self:StartIntervalThink(FrameTime())
end

function modifier_meepo_poof_30lvl:OnRefresh(data)
	self:OnCreated(data)
end

function modifier_meepo_poof_30lvl:OnDestroy()
	if not IsServer() then
		return
	end
	self:GetParent().poof_bkb = nil
end

function modifier_meepo_poof_30lvl:OnIntervalThink()
	if self.ability:IsInAbilityPhase() then
		return
	end
	self:Destroy()
end

function modifier_meepo_poof_30lvl:CheckState()
	return {
		[MODIFIER_STATE_DEBUFF_IMMUNE] = true,
	}
end

function modifier_meepo_poof_30lvl:GetEffectName()
	return "particles/items5_fx/minotaur_horn.vpcf" --"particles/items_fx/black_king_bar_avatar.vpcf"
end

LinkLuaModifier("modifier_meepo_earthbind_30lvl", "heroes/meepo/meepo_30_level_tracker", LUA_MODIFIER_MOTION_NONE)

modifier_meepo_earthbind_30lvl = class({})
--Classifications template
function modifier_meepo_earthbind_30lvl:IsHidden()
	return true
end

function modifier_meepo_earthbind_30lvl:IsDebuff()
	return false
end

function modifier_meepo_earthbind_30lvl:IsPurgable()
	return false
end

function modifier_meepo_earthbind_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_meepo_earthbind_30lvl:IsStunDebuff()
	return false
end

function modifier_meepo_earthbind_30lvl:RemoveOnDeath()
	return true
end

function modifier_meepo_earthbind_30lvl:DestroyOnExpire()
	return true
end

function modifier_meepo_earthbind_30lvl:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_meepo_earthbind_30lvl:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT
	}
end

function modifier_meepo_earthbind_30lvl:GetModifierMoveSpeedBonus_Constant()
	return self:GetStackCount()
end

LinkLuaModifier("modifier_meepo_ransack_30lvl", "heroes/meepo/meepo_30_level_tracker", LUA_MODIFIER_MOTION_NONE)

modifier_meepo_ransack_30lvl = class({})
--Classifications template
function modifier_meepo_ransack_30lvl:IsHidden()
	return true
end

function modifier_meepo_ransack_30lvl:IsDebuff()
	return false
end

function modifier_meepo_ransack_30lvl:IsPurgable()
	return false
end

function modifier_meepo_ransack_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_meepo_ransack_30lvl:IsStunDebuff()
	return false
end

function modifier_meepo_ransack_30lvl:RemoveOnDeath()
	return false
end

function modifier_meepo_ransack_30lvl:DestroyOnExpire()
	return false
end

function modifier_meepo_ransack_30lvl:OnCreated()
	if not IsServer() then
		return
	end
	self:GetParent():SetAttackCapability(DOTA_UNIT_CAP_RANGED_ATTACK)
end

function modifier_meepo_ransack_30lvl:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
		MODIFIER_PROPERTY_PROJECTILE_NAME,
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

function modifier_meepo_ransack_30lvl:GetModifierAttackRangeBonus()
	return 500
end

function modifier_meepo_ransack_30lvl:GetModifierProjectileName()
	return "particles/meepo_e/stone_sphere/meepo_e_tracking_projectile.vpcf"
end

function modifier_meepo_ransack_30lvl:CustomOnAttackLanded(data)
	if data.attacker == self:GetParent() then
		local mod = data.target:FindModifierByNameAndCaster("modifier_meepo_ransack_30lvl_geo", data.attacker)
		if not mod then
			mod = data.target:AddNewModifier(data.attacker, self:GetAbility(), "modifier_meepo_ransack_30lvl_geo", {duration = 2})
		else
			mod:SetDuration(2, true)
		end
	end
end

LinkLuaModifier("modifier_meepo_ransack_30lvl_geo", "heroes/meepo/meepo_30_level_tracker", LUA_MODIFIER_MOTION_NONE)

modifier_meepo_ransack_30lvl_geo = class({})
--Classifications template
function modifier_meepo_ransack_30lvl_geo:GetTexture()
	return "meepo_geostrike"
end

function modifier_meepo_ransack_30lvl_geo:IsHidden()
	return false
end

function modifier_meepo_ransack_30lvl_geo:IsDebuff()
	return true
end

function modifier_meepo_ransack_30lvl_geo:IsPurgable()
	return true
end

function modifier_meepo_ransack_30lvl_geo:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_meepo_ransack_30lvl_geo:IsStunDebuff()
	return false
end

function modifier_meepo_ransack_30lvl_geo:RemoveOnDeath()
	return true
end

function modifier_meepo_ransack_30lvl_geo:DestroyOnExpire()
	return true
end

function modifier_meepo_ransack_30lvl_geo:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_meepo_ransack_30lvl_geo:OnCreated()
	if not IsServer() then
		return
	end
	self:StartIntervalThink(1)
end

function modifier_meepo_ransack_30lvl_geo:OnIntervalThink()
	ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = 20,
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = 0,
		ability = self:GetAbility()
	})
end

function modifier_meepo_ransack_30lvl_geo:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end

function modifier_meepo_ransack_30lvl_geo:GetModifierMoveSpeedBonus_Percentage()
	return -20
end