item_travel_boots_boots_of_bearing_guardian_greaves = class({})

function item_travel_boots_boots_of_bearing_guardian_greaves:GetIntrinsicModifierName()
	return "modifier_item_travel_boots_boots_of_bearing_guardian_greaves"
end

function item_travel_boots_boots_of_bearing_guardian_greaves:OnSpellStart()
    self.location = self:GetCursorPosition()
	local caster = self:GetCaster()
	local ability = self
	local max_distance = ability:GetSpecialValueFor("maximum_distance")
	local start_pfx_name = "particles/items2_fx/teleport_start.vpcf"
	local end_pfx_name = "particles/items2_fx/teleport_end.vpcf"

	EmitSoundOn("Portal.Loop_Disappear", caster)
	self.unit = CreateUnitByName("npc_dota_companion", self.location, false, nil, nil, caster:GetTeamNumber())
    self.unit:AddNewModifier(self.unit, self, "modifier_bounty_hunter_shuriken_toss_lua_dummy", {})
    self.unit:SetAbsOrigin(self.location)

    EmitSoundOn("Portal.Loop_Appear", self.unit)
	MinimapEvent(caster:GetTeamNumber(), caster, self.location.x, self.location.y, DOTA_MINIMAP_EVENT_TEAMMATE_TELEPORTING, ability:GetChannelTime())
	self.buff = caster:AddNewModifier(caster, ability, "modifier_item_travel_boots_boots_of_bearing_guardian_greaves_teleporting", {duration = ability:GetChannelTime()})
	self.start_pfx = ParticleManager:CreateParticle(start_pfx_name, PATTACH_POINT_FOLLOW, caster)
	ParticleManager:SetParticleControl(self.start_pfx, 0, caster:GetAbsOrigin())
	ParticleManager:SetParticleControl(self.start_pfx, 2, Vector(255,255,0))
	ParticleManager:SetParticleControl(self.start_pfx, 3, caster:GetAbsOrigin())
	ParticleManager:SetParticleControl(self.start_pfx, 4, caster:GetAbsOrigin())
	ParticleManager:SetParticleControl(self.start_pfx, 5, Vector(ability:GetChannelTime(),0,0))
	ParticleManager:SetParticleControl(self.start_pfx, 6, caster:GetAbsOrigin())
	self.end_pfx = ParticleManager:CreateParticle(end_pfx_name, PATTACH_POINT, caster)
	ParticleManager:SetParticleControlEnt(self.end_pfx, 0, self.unit, PATTACH_POINT_FOLLOW, "", self.location, true)
	ParticleManager:SetParticleControlEnt(self.end_pfx, 1, self.unit, PATTACH_POINT_FOLLOW, "", self.location, true)
	ParticleManager:SetParticleControlEnt(self.end_pfx, 5, self.unit, PATTACH_POINT_FOLLOW, "", self.location, true)
	ParticleManager:SetParticleControl(self.end_pfx, 4, Vector(1,0,0))
	ParticleManager:SetParticleControlEnt(self.end_pfx, 3, caster, PATTACH_POINT_FOLLOW, "", self.location, true)
	self.buff:AddParticle(self.start_pfx, false, false, 1, false, false)
	self.buff:AddParticle(self.end_pfx, false, false, 1, false, false)
end

function item_travel_boots_boots_of_bearing_guardian_greaves:OnChannelThink( fInterval )
	AddFOWViewer(self:GetCaster():GetTeamNumber(), self.location, self:GetSpecialValueFor("vision_radius"), FrameTime(), false)
end

function item_travel_boots_boots_of_bearing_guardian_greaves:OnChannelFinish( bInterrupted )
	local caster = self:GetCaster()
	local ability = self
	if bInterrupted then
        self.buff.interrupt = true
		self.buff:Destroy()
	else
		EmitSoundOnLocationWithCaster(caster:GetAbsOrigin(), "Portal.Hero_Disappear", caster)
		FindClearSpaceForUnit(caster, self.unit:GetAbsOrigin(), true)
		EmitSoundOnLocationWithCaster(caster:GetAbsOrigin(), "Portal.Hero_Appear", caster)
	end
	local manaReplenishAmount = self:GetSpecialValueFor("replenish_mana")
	local healAmount = self:GetSpecialValueFor("replenish_health")
	self:GetCaster():Purge(false, true, false, false, false)

	local particleCast = ParticleManager:CreateParticle("particles/items3_fx/warmage.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
	ParticleManager:ReleaseParticleIndex(particleCast)
	self:GetCaster():EmitSound("Item.GuardianGreaves.Activate")
	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetSpecialValueFor("replenish_radius"), DOTA_UNIT_TARGET_TEAM_FRIENDLY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
	for _, hero in pairs(units) do
		SendOverheadEventMessage(hero:GetPlayerOwner(), OVERHEAD_ALERT_HEAL, hero, healAmount, self:GetCaster():GetPlayerOwner())
		hero:Heal(healAmount, self)
		if hero:IsHero() then
			local particleHeal = ParticleManager:CreateParticle("particles/items3_fx/warmage_recipient.vpcf", PATTACH_ABSORIGIN_FOLLOW, hero)
			ParticleManager:ReleaseParticleIndex(particleHeal)
		else
			local particleHealNonHero = ParticleManager:CreateParticle("particles/items3_fx/warmage_recipient_nonhero.vpcf", PATTACH_ABSORIGIN_FOLLOW, hero)
			ParticleManager:ReleaseParticleIndex(particleHealNonHero)
		end

		SendOverheadEventMessage(hero:GetPlayerOwner(), OVERHEAD_ALERT_MANA_ADD, hero, manaReplenishAmount, self:GetCaster():GetPlayerOwner())
		hero:GiveMana(manaReplenishAmount)
	end
	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_FRIENDLY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
	for k, v in pairs(units) do
		v:AddNewModifier(self:GetCaster(), self, "modifier_item_boots_of_bearing_active_lua", {duration = self:GetSpecialValueFor("duration")})
		v:AddNewModifier(self:GetCaster(), self, "modifier_item_boots_of_bearing_lua_hidden_unslow", {duration = self:GetSpecialValueFor("bonus_ms_duration")})
	end
	StopSoundOn("Portal.Loop_Disappear", caster)
	StopSoundOn("Portal.Loop_Appear", self.unit)
	UTIL_Remove(self.unit)

	MinimapEvent(caster:GetTeamNumber(), caster, self.location.x, self.location.y, DOTA_MINIMAP_EVENT_TEAMMATE_TELEPORTING, -1)
end

LinkLuaModifier("modifier_item_travel_boots_boots_of_bearing_guardian_greaves_teleporting", "items/item_travel_boots_boots_of_bearing_guardian_greaves.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier( "modifier_bounty_hunter_shuriken_toss_lua_dummy", "heroes/bounty_hunter/bounty_hunter_shuriken_toss_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_item_boots_of_bearing_lua_hidden_unslow", "items/item_boots_of_bearing_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_boots_of_bearing_active_lua", "items/item_boots_of_bearing_lua.lua", LUA_MODIFIER_MOTION_NONE)

modifier_item_travel_boots_boots_of_bearing_guardian_greaves_teleporting = modifier_item_travel_boots_boots_of_bearing_guardian_greaves_teleporting or class({})

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_teleporting:IsHidden() return false end
function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_teleporting:IsPurgable() return false end
function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_teleporting:IsDebuff() return false end
function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_teleporting:RemoveOnDeath() return true end
function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_teleporting:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_teleporting:OnCreated()
	if not IsServer() then return end
	self:GetCaster():StartGesture(ACT_DOTA_TELEPORT)
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_teleporting:OnDestroy()
	if not IsServer() then return end
	self:GetCaster():FadeGesture(ACT_DOTA_TELEPORT)
    if not self.interrupt then
	    self:GetCaster():StartGesture(ACT_DOTA_TELEPORT_END)
    end
end

modifier_item_travel_boots_boots_of_bearing_guardian_greaves = class({})

LinkLuaModifier("modifier_item_travel_boots_boots_of_bearing_guardian_greaves", "items/item_travel_boots_boots_of_bearing_guardian_greaves.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura", "items/item_travel_boots_boots_of_bearing_guardian_greaves.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:IsHidden()
	return true
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:IsDebuff()
	return false
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:IsPurgable()
	return false
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:IsStunDebuff()
	return false
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:RemoveOnDeath()
	return false
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:DestroyOnExpire()
	return false
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT
	}
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:GetModifierBonusStats_Strength()
	return self:GetAbility():GetSpecialValueFor("bonus_str")
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:GetModifierBonusStats_Intellect()
	return self:GetAbility():GetSpecialValueFor("bonus_int")
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:GetModifierMoveSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("bonus_movement_speed")
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:GetModifierConstantHealthRegen()
	return self:GetAbility():GetSpecialValueFor("bonus_health_regen")
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:GetModifierConstantManaRegen()
	return self:GetAbility():GetSpecialValueFor("mana_regen")
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:GetModifierPhysicalArmorBonus()
	return self:GetAbility():GetSpecialValueFor("mana_regen")
end
--------------------------------------------------------------------------------
-- Aura Effects
function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:IsAura()
	return not self:GetParent():IsIllusion()
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:GetModifierAura()
	return "modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura"
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:GetAuraRadius()
	return self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:GetAuraDuration()
	return 0.5
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves:GetAuraSearchFlags()
	return 0
end

modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura = class({})
--Classifications template
function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura:IsHidden()
	return false
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura:IsDebuff()
	return false
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura:IsPurgable()
	return false
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura:IsStunDebuff()
	return false
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura:RemoveOnDeath()
	return true
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura:DestroyOnExpire()
	return true
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura:OnCreated()
    if not IsServer() then
        return
    end
    self:OnIntervalThink()
    self:StartIntervalThink(FrameTime())
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura:OnIntervalThink()
    local c = self:GetCaster():GetCountItemsInInventoryAndBackpack(self:GetAbility())
    if c > 1 then
        self:SetStackCount(c)
    else
        self:SetStackCount(0)
    end
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
	}
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura:GetModifierMoveSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("aura_movement_speed") * math.max(self:GetStackCount(), 1)
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura:GetModifierPhysicalArmorBonus()
	if self:GetParent():IsHero() and self:GetParent():GetHealthPercent() < self:GetAbility():GetSpecialValueFor("aura_bonus_threshold") then
		return self:GetAbility():GetSpecialValueFor("aura_armor_bonus") * math.max(self:GetStackCount(), 1)
	end
	return self:GetAbility():GetSpecialValueFor("aura_armor") * math.max(self:GetStackCount(), 1)
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura:GetModifierConstantHealthRegen()
	if self:GetParent():IsHero() and self:GetParent():GetHealthPercent() < self:GetAbility():GetSpecialValueFor("aura_bonus_threshold") then
		return self:GetAbility():GetSpecialValueFor("aura_health_regen_bonus") * math.max(self:GetStackCount(), 1)
	end
	return self:GetAbility():GetSpecialValueFor("aura_health_regen") * math.max(self:GetStackCount(), 1)
end

function modifier_item_travel_boots_boots_of_bearing_guardian_greaves_aura:GetModifierConstantManaRegen()
	if self:GetParent():IsHero() and self:GetParent():GetHealthPercent() < self:GetAbility():GetSpecialValueFor("aura_bonus_threshold") then
		return self:GetAbility():GetSpecialValueFor("aura_mana_regen_bonus") * math.max(self:GetStackCount(), 1)
	end
	return self:GetAbility():GetSpecialValueFor("aura_mana_regen") * math.max(self:GetStackCount(), 1)
end