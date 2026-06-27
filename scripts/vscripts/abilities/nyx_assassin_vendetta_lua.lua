LinkLuaModifier("modifier_nyx_assassin_vendetta_lua", "abilities/nyx_assassin_vendetta_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_nyx_assassin_vendetta_lua_pathing", "abilities/nyx_assassin_vendetta_lua", LUA_MODIFIER_MOTION_NONE)

nyx_assassin_vendetta_lua = class({})

function nyx_assassin_vendetta_lua:Precache(context)
    PrecacheResource( "particle", "particles/units/heroes/hero_slark/slark_shadow_dance_dummy.vpcf", context )
    PrecacheResource( "particle", "particles/status_fx/status_effect_slark_shadow_dance.vpcf", context )
    PrecacheResource( "particle_folder", "particles/units/heroes/hero_nyx_assassin/", context )
end

function nyx_assassin_vendetta_lua:OnSpellStart()
    if not IsServer() then return end
    local duration = self:GetSpecialValueFor("duration")
    self:GetCaster():EmitSound("Hero_NyxAssassin.Vendetta")
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_nyx_assassin_vendetta_lua", {duration = duration})	
end

modifier_nyx_assassin_vendetta_lua = class({})
function modifier_nyx_assassin_vendetta_lua:IsPurgable() return false end
function modifier_nyx_assassin_vendetta_lua:IsPurgeException() return false end

function modifier_nyx_assassin_vendetta_lua:OnCreated()
    self.movement_speed = self:GetAbility():GetSpecialValueFor("movement_speed")
    self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
    self.attack_animation_bonus = self:GetAbility():GetSpecialValueFor("attack_animation_bonus")
    self.attack_range_bonus = self:GetAbility():GetSpecialValueFor("attack_range_bonus")
    if not IsServer() then return end
	if self:GetAbility():GetSpecialValueFor("free_pathing_duration") > 0 then
		self.mod = self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_nyx_assassin_vendetta_lua_pathing", {duration = self:GetAbility():GetSpecialValueFor("free_pathing_duration")})
	end

    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_nyx_assassin/nyx_assassin_vendetta_start.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, self:GetParent():GetAbsOrigin())
    self:AddParticle(particle, false, false, -1, false, false)
end

function modifier_nyx_assassin_vendetta_lua:OnRefresh()
    self:OnCreated()
end

function modifier_nyx_assassin_vendetta_lua:OnDestroy()
	if not IsServer() then
		return
	end
	if self.mod then
		self.mod:Destroy()
	end
end

function modifier_nyx_assassin_vendetta_lua:CheckState()
    return
    {
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_INVISIBLE] = true,
        -- [MODIFIER_STATE_FORCED_FLYING_VISION] = true,
    }
end

function modifier_nyx_assassin_vendetta_lua:DeclareFunctions()
	return
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_EVENT_ON_ABILITY_EXECUTED,
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS_UNIQUE,
		MODIFIER_PROPERTY_INVISIBILITY_LEVEL,
        MODIFIER_PROPERTY_ATTACK_ANIM_TIME_PERCENTAGE,
        MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
    }
end

function modifier_nyx_assassin_vendetta_lua:GetModifierAttackRangeBonusUnique()
    return self.attack_range_bonus
end

function modifier_nyx_assassin_vendetta_lua:GetModifierInvisibilityLevel()
	return 1
end

function modifier_nyx_assassin_vendetta_lua:GetModifierPercentageAttackAnimTime()
	return self.attack_animation_bonus
end

function modifier_nyx_assassin_vendetta_lua:GetActivityTranslationModifiers()
	return "vendetta"
end

function modifier_nyx_assassin_vendetta_lua:GetModifierMoveSpeedBonus_Percentage()
	return self.movement_speed
end

function modifier_nyx_assassin_vendetta_lua:CustomOnAttack(params)
	if not IsServer() then return end
	if params.attacker ~= self:GetParent() then return end
    local target = params.target
	local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_nyx_assassin/nyx_assassin_vendetta.vpcf", PATTACH_CUSTOMORIGIN, self:GetParent())
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin() )
    ParticleManager:SetParticleControl(particle, 1, target:GetAbsOrigin() )
    ParticleManager:SetParticleControlForward(particle, 0, self:GetParent():GetForwardVector())
end

function modifier_nyx_assassin_vendetta_lua:CustomOnAttackLanded(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end
    local target = params.target
    target:EmitSound("Hero_NyxAssassin.Vendetta.Crit")
	if self:GetAbility():GetSpecialValueFor("break_duration") > 0 then
		target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_nyx_assassin_vendetta_break", {duration = self:GetAbility():GetSpecialValueFor("break_duration")})
	end
    local pfx_damage = ApplyDamage({victim = target, attacker = self:GetParent(), damage = self.bonus_damage, damage_type = DAMAGE_TYPE_MAGICAL, ability = self:GetAbility() })
    SendOverheadEventMessage(nil, OVERHEAD_ALERT_CRITICAL, target, self.bonus_damage, nil)
	self:Destroy()
end

function modifier_nyx_assassin_vendetta_lua:CustomOnAbilityExecuted(data)
	if data.unit == self:GetParent() then
		if data.ability:GetAbilityName() ~= "nyx_assassin_spiked_carapace" then
			self:Destroy()
		end
	end
end

modifier_nyx_assassin_vendetta_lua_pathing = class({})
--Classifications template
function modifier_nyx_assassin_vendetta_lua_pathing:IsHidden()
	return false
end

function modifier_nyx_assassin_vendetta_lua_pathing:IsDebuff()
	return false
end

function modifier_nyx_assassin_vendetta_lua_pathing:IsPurgable()
	return false
end

function modifier_nyx_assassin_vendetta_lua_pathing:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_nyx_assassin_vendetta_lua_pathing:IsStunDebuff()
	return false
end

function modifier_nyx_assassin_vendetta_lua_pathing:RemoveOnDeath()
	return true
end

function modifier_nyx_assassin_vendetta_lua_pathing:DestroyOnExpire()
	return true
end

function modifier_nyx_assassin_vendetta_lua_pathing:CheckState()
	return {
		[MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
	}
end

function modifier_nyx_assassin_vendetta_lua_pathing:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT
	}
end

function modifier_nyx_assassin_vendetta_lua_pathing:GetModifierMoveSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("free_pathing_movement_speed_bonus")
end