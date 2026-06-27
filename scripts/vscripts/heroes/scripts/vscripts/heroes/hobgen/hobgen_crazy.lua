hobgen_crazy = class({})

LinkLuaModifier("modifier_hobgen_crazy", "heroes/hobgen/hobgen_crazy", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_hobgen_attack_sound", "heroes/hobgen/modifier_hobgen_attack_sound", LUA_MODIFIER_MOTION_NONE)

function hobgen_crazy:Spawn()
    if not IsServer() then return end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_hobgen_attack_sound", {})
end

function hobgen_crazy:Precache(context)
    PrecacheResource( "particle", 'particles/underlords/hobgen/hobgen_base_attack_crazy.vpcf', context )
    PrecacheResource( "particle", 'particles/underlords/hobgen/hobgen_explosivo_drain_bomb.vpcf', context )
    PrecacheResource( "particle", 'particles/underlords/hobgen/hobgen_letsgocrazy_buff.vpcf', context )
end

function hobgen_crazy:OnAbilityPhaseStart()
    local pcf = ParticleManager:CreateParticle("particles/underlords/hobgen/hobgen_explosivo_drain_bomb.vpcf", PATTACH_POINT_FOLLOW, self:GetCaster())
    ParticleManager:ReleaseParticleIndex(pcf)
end

function hobgen_crazy:OnSpellStart()
    self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_6)
    EmitSoundOn("Underlord_Hobgen.LetsGoCrazy", self:GetCaster())
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_hobgen_crazy", {duration = self:GetSpecialValueFor("duration") + self:GetSpecialValueFor("transform_time")})
end

modifier_hobgen_crazy = class({})
--Classifications template
function modifier_hobgen_crazy:IsHidden()
    return false
end

function modifier_hobgen_crazy:IsDebuff()
    return false
end

function modifier_hobgen_crazy:IsPurgable()
    return false
end

function modifier_hobgen_crazy:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_hobgen_crazy:IsStunDebuff()
    return false
end

function modifier_hobgen_crazy:RemoveOnDeath()
    return true
end

function modifier_hobgen_crazy:DestroyOnExpire()
    return true
end

function modifier_hobgen_crazy:OnCreated()
    self.stun = true
    self.attack_range = self:GetAbility():GetSpecialValueFor("attack_range")
    self.attack_speed = self:GetAbility():GetSpecialValueFor("attack_speed")
    self.move_speed = self:GetAbility():GetSpecialValueFor("move_speed")
    self.addition_damage = self:GetAbility():GetSpecialValueFor("addition_damage")
    self.tranform_time = self:GetAbility():GetSpecialValueFor("tranform_time")
    self:StartIntervalThink(0.35)
    if not IsServer() then
        return
    end
    ProjectileManager:ProjectileDodge( self:GetParent() )
	self:GetParent():Purge( false, true, false, false, false )
end

function modifier_hobgen_crazy:OnRefresh()
    self.stun = true
    self.attack_range = self:GetAbility():GetSpecialValueFor("attack_range")
    self.attack_speed = self:GetAbility():GetSpecialValueFor("attack_speed")
    self.move_speed = self:GetAbility():GetSpecialValueFor("move_speed")
    self.addition_damage = self:GetAbility():GetSpecialValueFor("addition_damage")
    self.tranform_time = self:GetAbility():GetSpecialValueFor("tranform_time")
    self:StartIntervalThink(0.35)
    if not IsServer() then
        return
    end
    ProjectileManager:ProjectileDodge( self:GetParent() )
	self:GetParent():Purge( false, true, false, false, false )
end

function modifier_hobgen_crazy:OnIntervalThink()
    self.stun = false
    self:StartIntervalThink(-1)
end

function modifier_hobgen_crazy:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = self.stun or nil,
        [MODIFIER_STATE_INVULNERABLE] = self.stun or nil
    }
end

function modifier_hobgen_crazy:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_PROJECTILE_NAME
    }
end

function modifier_hobgen_crazy:GetModifierAttackRangeBonus()
    return self.attack_range
end

function modifier_hobgen_crazy:GetModifierAttackSpeedBonus_Constant()
    return self.attack_speed
end

function modifier_hobgen_crazy:GetModifierMoveSpeedBonus_Percentage()
    return self.move_speed
end

function modifier_hobgen_crazy:GetModifierTotalDamageOutgoing_Percentage(data)
    if (data.target:HasModifier("modifier_hobgen_flame_debuff") or data.target:HasModifier("modifier_hobgen_burnout_controll_fire") or data.target:HasModifier("modifier_hobgen_friendly_fire_slow")) then
        return self.addition_damage
    end
    return 0
end

function modifier_hobgen_crazy:GetModifierProjectileName()
    return "particles/underlords/hobgen/hobgen_base_attack_crazy.vpcf"
end

function modifier_hobgen_crazy:GetEffectName()
    return "particles/underlords/hobgen/hobgen_letsgocrazy_buff.vpcf"
end

function modifier_hobgen_crazy:GetEffectAttachType()
    return PATTACH_POINT_FOLLOW
end