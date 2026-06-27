LinkLuaModifier( "modifier_life_stealer_open_wounds_lua", "heroes/life_stealer/life_stealer_open_wounds_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_life_stealer_open_wounds_lua_passive", "heroes/life_stealer/life_stealer_open_wounds_lua.lua", LUA_MODIFIER_MOTION_NONE )

life_stealer_open_wounds_lua = class({})

function life_stealer_open_wounds_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "life_stealer_open_wounds_30lvl"
	end
	return "life_stealer_open_wounds"
end

function life_stealer_open_wounds_lua:GetBehavior()
	if self:bIsUpgraded() then
		return DOTA_ABILITY_BEHAVIOR_PASSIVE
	end
	return self.BaseClass.GetBehavior(self)
end

function life_stealer_open_wounds_lua:GetCastRange(vLocation, hTarget)
	if self:bIsUpgraded() then
		return 0
	end
	return self.BaseClass.GetCastRange(self, vLocation, hTarget)
end

function life_stealer_open_wounds_lua:GetCooldown(iLevel)
	if self:bIsUpgraded() then
		return self:GetLevelSpecialValueFor("cooldown", min(self:GetLevel(), 3))
	end
	return self.BaseClass.GetCooldown(self, iLevel)
end

function life_stealer_open_wounds_lua:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()

    EmitSoundOn("Hero_LifeStealer.OpenWounds.Cast", caster)
    -- EmitSoundOn("Hero_LifeStealer.OpenWounds", target)
	if target:TriggerSpellAbsorb( self ) then return end
    target:AddNewModifier(caster, self, "modifier_life_stealer_open_wounds_lua", {duration = self:GetSpecialValueFor("duration") * (1 - target:GetStatusResistance())})
end

function life_stealer_open_wounds_lua:GetIntrinsicModifierName()
	return "modifier_life_stealer_open_wounds_lua_passive"
end

modifier_life_stealer_open_wounds_lua_passive = class({})
function modifier_life_stealer_open_wounds_lua_passive:IsHidden() return true end
function modifier_life_stealer_open_wounds_lua_passive:IsDebuff() return false end
function modifier_life_stealer_open_wounds_lua_passive:IsPurgable() return false end
function modifier_life_stealer_open_wounds_lua_passive:IsPurgeException() return false end
function modifier_life_stealer_open_wounds_lua_passive:IsStunDebuff() return false end
function modifier_life_stealer_open_wounds_lua_passive:RemoveOnDeath() return false end
function modifier_life_stealer_open_wounds_lua_passive:DestroyOnExpire() return false end

function modifier_life_stealer_open_wounds_lua_passive:OnCreated()
	self.ability = self:GetAbility()
	self.duration = self:GetAbility():GetSpecialValueFor("duration")
end

function modifier_life_stealer_open_wounds_lua_passive:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

function modifier_life_stealer_open_wounds_lua_passive:CustomOnAttackLanded(data)
	if not self.ability:bIsUpgraded() then return end
	if data.attacker ~= self:GetParent() then return end
	if self:GetCaster():PassivesDisabled() then return end
	if data.attacker:GetTeamNumber()==data.target:GetTeamNumber() then return end
	if data.attacker:IsOther() or data.attacker:IsBuilding() then return end

    data.target:AddNewModifier(self:GetCaster(), self.ability, "modifier_life_stealer_open_wounds_lua", {duration = self.duration * (1 - data.target:GetStatusResistance())})
end

function modifier_life_stealer_open_wounds_lua_passive:OnAbilityFullyCast(data)
	if data.ability:GetAbilityName() == "life_stealer_infest" and self:GetCaster():HasShard() then
		local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, data.ability:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _,unit in pairs(units) do
			unit:AddNewModifier(self:GetCaster(), data.ability, "modifier_life_stealer_open_wounds_lua", {duration = self:GetAbility():GetSpecialValueFor("duration") * (1 - unit:GetStatusResistance())})
		end
	end
end

modifier_life_stealer_open_wounds_lua = class({})
function modifier_life_stealer_open_wounds_lua:IsHidden() return false end
function modifier_life_stealer_open_wounds_lua:IsDebuff() return true end
function modifier_life_stealer_open_wounds_lua:IsPurgable() return true end
function modifier_life_stealer_open_wounds_lua:IsPurgeException() return false end
function modifier_life_stealer_open_wounds_lua:IsStunDebuff() return false end
function modifier_life_stealer_open_wounds_lua:RemoveOnDeath() return true end
function modifier_life_stealer_open_wounds_lua:DestroyOnExpire() return true end

function modifier_life_stealer_open_wounds_lua:OnCreated(table)
	self.slow_tooltip = self:GetAbility():GetSpecialValueFor("slow_tooltip")
	self.slow_decay = ( self.slow / self:GetRemainingTime() ) * 0.5
    self:StartIntervalThink(0.5)
	if not IsServer() then return end
    EmitSoundOn("Hero_LifeStealer.OpenWounds", target)
	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_life_stealer/life_stealer_open_wounds_impact.vpcf", PATTACH_POINT, self:GetParent())
	ParticleManager:SetParticleControl(pcf, PATTACH_POINT, self:GetParent():GetAbsOrigin())
	ParticleManager:ReleaseParticleIndex(pcf)
end

function modifier_life_stealer_open_wounds_lua:OnIntervalThink()
	self.slow = self.slow - self.slow_decay
end

function modifier_life_stealer_open_wounds_lua:OnDestroy()
	if not IsServer() then return end

	if not self:GetParent():IsAlive() then
		self:GetAbility():EndCooldown()
	end
end

function modifier_life_stealer_open_wounds_lua:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
    }
end

function modifier_life_stealer_open_wounds_lua:CustomOnTakeDamage(params)
    if params.attacker:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
        local heal = params.damage * self:GetAbility():GetSpecialValueFor("heal_percent")/100
		params.attacker:HealWithParams(heal, self:GetAbility(), true, true, self:GetCaster(), false)
		SendOverheadEventMessage(params.attacker, OVERHEAD_ALERT_HEAL, params.attacker, heal, params.attacker)
	end
end

function modifier_life_stealer_open_wounds_lua:GetModifierMoveSpeedBonus_Percentage()
    return self.slow
end

function modifier_life_stealer_open_wounds_lua:GetEffectName()
    return "particles/units/heroes/hero_life_stealer/life_stealer_open_wounds.vpcf"
end

function modifier_life_stealer_open_wounds_lua:GetEffectAttachType()
    return PATTACH_POINT_FOLLOW
end

function modifier_life_stealer_open_wounds_lua:GetStatusEffectName()
    return "particles/status_fx/status_effect_life_stealer_open_wounds.vpcf"
end

function modifier_life_stealer_open_wounds_lua:StatusEffectPriority()
    return 10
end