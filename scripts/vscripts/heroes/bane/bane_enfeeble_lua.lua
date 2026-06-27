LinkLuaModifier( "modifier_bane_enfeeble_lua", "heroes/bane/bane_enfeeble_lua.lua", LUA_MODIFIER_MOTION_NONE )

bane_enfeeble_lua = class({})

function bane_enfeeble_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "bane_enfeeble_30lvl"
    end
    return "bane_enfeeble"
end

function bane_enfeeble_lua:CastFilterResultTarget(target)
	if self:bIsUpgraded() then
		return UnitFilter(target, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, self:GetCaster():GetTeamNumber())
	end
	return UnitFilter(target, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, self:GetCaster():GetTeamNumber())
end

function bane_enfeeble_lua:OnSpellStart()
	local target = self:GetCursorTarget()
	local caster = self:GetCaster()
	if target:GetTeamNumber() ~= caster:GetTeamNumber() then
		target:AddNewModifier(caster, self, "modifier_bane_enfeeble_effect", {duration = self:GetSpecialValueFor("duration") * (1 - target:GetStatusResistance())})
	else
		target:AddNewModifier(caster, self, "modifier_bane_enfeeble_lua", {duration = self:GetSpecialValueFor("duration")})
	end
	EmitSoundOn("Hero_Bane.Enfeeble", caster)
end

modifier_bane_enfeeble_lua = class({})
--Classifications template
function modifier_bane_enfeeble_lua:IsHidden()
	return false
end

function modifier_bane_enfeeble_lua:IsDebuff()
	return self.is_enemy
end

function modifier_bane_enfeeble_lua:IsPurgable()
	return true
end

function modifier_bane_enfeeble_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_bane_enfeeble_lua:IsStunDebuff()
	return false
end

function modifier_bane_enfeeble_lua:RemoveOnDeath()
	return true
end

function modifier_bane_enfeeble_lua:DestroyOnExpire()
	return true
end

function modifier_bane_enfeeble_lua:OnCreated()
	self.is_enemy = self:GetCaster():GetTeamNumber() ~= self:GetParent():GetTeamNumber()
	self.enfeeble_tick_damage = self:GetAbility():GetSpecialValueFor("enfeeble_tick_damage")
	self.damage_reduction = self:GetAbility():GetSpecialValueFor("damage_reduction")
	self.cast_reduction = self:GetAbility():GetSpecialValueFor("cast_reduction") / 100
	if self.is_enemy then
		self.damage_reduction = self.damage_reduction * -1
		self.cast_reduction = self.cast_reduction * -1
	end
	if not IsServer() then
		return
	end
	local damage_tick_rate = self:GetAbility():GetSpecialValueFor("damage_tick_rate")
	self:StartIntervalThink(damage_tick_rate)
end

function modifier_bane_enfeeble_lua:OnIntervalThink()
	if self.is_enemy then
		ApplyDamage({
			victim = self:GetParent(),
			attacker = self:GetCaster(),
			damage = self.enfeeble_tick_damage,
			damage_type = DAMAGE_TYPE_PURE,
			damage_flags = DOTA_DAMAGE_FLAG_NONE,
			ability = self:GetAbility()
		})
	else
		self:GetParent():HealWithParams(self.enfeeble_tick_damage, self:GetAbility(), false, true, self:GetParent(), false)
		SendOverheadEventMessage(self:GetParent():GetPlayerOwner(), OVERHEAD_ALERT_HEAL, self:GetParent(), self.enfeeble_tick_damage, self:GetParent():GetPlayerOwner())
	end
end

function modifier_bane_enfeeble_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_CAST_RANGE_BONUS_STACKING,
		MODIFIER_PROPERTY_BASEDAMAGEOUTGOING_PERCENTAGE
	}
end

function modifier_bane_enfeeble_lua:GetModifierCastRangeBonusStacking(data)
	if self.lock_loop then
		return 
	end
	if not IsServer() then return end
	self.lock_loop = true
	local cast_range = data.ability:GetEffectiveCastRange(data.new_pos, data.target)
	self.lock_loop = false
	return self.cast_reduction * cast_range
end

function modifier_bane_enfeeble_lua:GetModifierBaseDamageOutgoing_Percentage()
	return self.damage_reduction
end

function modifier_bane_enfeeble_lua:GetEffectName()
	return "particles/units/heroes/hero_bane/bane_enfeeble.vpcf"
end

function modifier_bane_enfeeble_lua:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end