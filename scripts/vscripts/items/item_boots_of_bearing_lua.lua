item_boots_of_bearing_lua = class({})

function item_boots_of_bearing_lua:OnSpellStart()
	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_FRIENDLY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
	for k, v in pairs(units) do
		v:AddNewModifier(self:GetCaster(), self, "modifier_item_boots_of_bearing_active_lua", {duration = self:GetSpecialValueFor("duration")})
		v:AddNewModifier(self:GetCaster(), self, "modifier_item_boots_of_bearing_lua_hidden_unslow", {duration = self:GetSpecialValueFor("bonus_ms_duration")})
	end
end

function item_boots_of_bearing_lua:GetIntrinsicModifierName()
	return "modifier_item_boots_of_bearing_lua"
end

modifier_item_boots_of_bearing_lua = class({})

LinkLuaModifier("modifier_item_boots_of_bearing_lua_hidden_unslow", "items/item_boots_of_bearing_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_boots_of_bearing_lua", "items/item_boots_of_bearing_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_boots_of_bearing_active_lua", "items/item_boots_of_bearing_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_boots_of_bearing_aura_lua", "items/item_boots_of_bearing_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_boots_of_bearing_lua:IsHidden()
	return true
end

function modifier_item_boots_of_bearing_lua:IsDebuff()
	return false
end

function modifier_item_boots_of_bearing_lua:IsPurgable()
	return false
end

function modifier_item_boots_of_bearing_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_boots_of_bearing_lua:IsStunDebuff()
	return false
end

function modifier_item_boots_of_bearing_lua:RemoveOnDeath()
	return false
end

function modifier_item_boots_of_bearing_lua:DestroyOnExpire()
	return false
end

function modifier_item_boots_of_bearing_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_boots_of_bearing_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT
	}
end

function modifier_item_boots_of_bearing_lua:GetModifierBonusStats_Strength()
	return self:GetAbility():GetSpecialValueFor("bonus_str")
end

function modifier_item_boots_of_bearing_lua:GetModifierBonusStats_Intellect()
	return self:GetAbility():GetSpecialValueFor("bonus_int")
end

function modifier_item_boots_of_bearing_lua:GetModifierMoveSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("bonus_movement_speed")
end

function modifier_item_boots_of_bearing_lua:GetModifierConstantHealthRegen()
	return self:GetAbility():GetSpecialValueFor("bonus_health_regen")
end
--------------------------------------------------------------------------------
-- Aura Effects
function modifier_item_boots_of_bearing_lua:IsAura()
	return not self:GetParent():IsIllusion()
end

function modifier_item_boots_of_bearing_lua:GetModifierAura()
	return "modifier_item_boots_of_bearing_aura_lua"
end

function modifier_item_boots_of_bearing_lua:GetAuraRadius()
	return self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_item_boots_of_bearing_lua:GetAuraDuration()
	return 0.5
end

function modifier_item_boots_of_bearing_lua:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_item_boots_of_bearing_lua:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_item_boots_of_bearing_lua:GetAuraSearchFlags()
	return 0
end

modifier_item_boots_of_bearing_aura_lua = class({})
--Classifications template
function modifier_item_boots_of_bearing_aura_lua:IsHidden()
	return false
end

function modifier_item_boots_of_bearing_aura_lua:IsDebuff()
	return false
end

function modifier_item_boots_of_bearing_aura_lua:IsPurgable()
	return false
end

function modifier_item_boots_of_bearing_aura_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_boots_of_bearing_aura_lua:IsStunDebuff()
	return false
end

function modifier_item_boots_of_bearing_aura_lua:RemoveOnDeath()
	return true
end

function modifier_item_boots_of_bearing_aura_lua:DestroyOnExpire()
	return true
end

function modifier_item_boots_of_bearing_aura_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_boots_of_bearing_aura_lua:OnCreated()
    if not IsServer() then
        return
    end
    self:OnIntervalThink()
    self:StartIntervalThink(FrameTime())
end

function modifier_item_boots_of_bearing_aura_lua:OnIntervalThink()
    local c = self:GetCaster():GetCountItemsInInventoryAndBackpack(self:GetAbility())
    if c > 1 then
        self:SetStackCount(c)
    else
        self:SetStackCount(0)
    end
end

function modifier_item_boots_of_bearing_aura_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT
	}
end

function modifier_item_boots_of_bearing_aura_lua:GetModifierMoveSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("aura_movement_speed") * math.max(self:GetStackCount(), 1)
end

modifier_item_boots_of_bearing_active_lua = class({})
--Classifications template
function modifier_item_boots_of_bearing_active_lua:IsHidden()
	return false
end

function modifier_item_boots_of_bearing_active_lua:IsDebuff()
	return false
end

function modifier_item_boots_of_bearing_active_lua:IsPurgable()
	return true
end

function modifier_item_boots_of_bearing_active_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_boots_of_bearing_active_lua:IsStunDebuff()
	return false
end

function modifier_item_boots_of_bearing_active_lua:RemoveOnDeath()
	return true
end

function modifier_item_boots_of_bearing_active_lua:DestroyOnExpire()
	return true
end

function modifier_item_boots_of_bearing_active_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_boots_of_bearing_active_lua:OnCreated()
	self.bonus_movement_speed_pct = self:GetAbility():GetSpecialValueFor("bonus_movement_speed_pct")
	self.bonus_attack_speed_pct = self:GetAbility():GetSpecialValueFor("bonus_attack_speed_pct")
end

function modifier_item_boots_of_bearing_active_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

function modifier_item_boots_of_bearing_active_lua:GetModifierMoveSpeedBonus_Percentage()
	return self.bonus_movement_speed_pct
end

function modifier_item_boots_of_bearing_active_lua:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_attack_speed_pct
end

modifier_item_boots_of_bearing_lua_hidden_unslow = class({})
--Classifications template
function modifier_item_boots_of_bearing_lua_hidden_unslow:IsHidden()
	return true
end

function modifier_item_boots_of_bearing_lua_hidden_unslow:IsDebuff()
	return false
end

function modifier_item_boots_of_bearing_lua_hidden_unslow:IsPurgable()
	return true
end

function modifier_item_boots_of_bearing_lua_hidden_unslow:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_boots_of_bearing_lua_hidden_unslow:IsStunDebuff()
	return false
end

function modifier_item_boots_of_bearing_lua_hidden_unslow:RemoveOnDeath()
	return true
end

function modifier_item_boots_of_bearing_lua_hidden_unslow:DestroyOnExpire()
	return true
end

function modifier_item_boots_of_bearing_lua_hidden_unslow:CheckState()
	return {
		[MODIFIER_STATE_UNSLOWABLE] = true
	}
end