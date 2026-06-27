anessix_regreat = class({})

LinkLuaModifier( "modifier_anessix_regreat", "heroes/anessix/anessix_regreat", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_anessix_phantom_pain_debuff", "heroes/anessix/anessix_phantom_pain", LUA_MODIFIER_MOTION_NONE)

function anessix_regreat:Precache(context)
    PrecacheResource( "particle", 'particles/underlords/anessix/anessix_enthrall_buff.vpcf', context )
    PrecacheResource( "particle", 'particles/underlords/anessix/anessix_enthrall_target.vpcf', context )
end

function anessix_regreat:OnSpellStart()
    self:GetCursorTarget():Purge(true, false, false, false, false)
    self:GetCursorTarget():AddNewModifier( self:GetCaster(), self, "modifier_anessix_regreat", { duration = self:GetSpecialValueFor( "duration" ) } )
    EmitSoundOn("Underlord_Anessix.MartyrsBoon.Target", self:GetCursorTarget())
    EmitSoundOn("Underlord_Anessix.MartyrsBoon.Cast", self:GetCaster())
end

modifier_anessix_regreat = class({})
--Classifications template
function modifier_anessix_regreat:IsHidden()
    return false
end

function modifier_anessix_regreat:IsDebuff()
    return true
end

function modifier_anessix_regreat:IsPurgable()
    return false
end

function modifier_anessix_regreat:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_anessix_regreat:IsStunDebuff()
    return false
end

function modifier_anessix_regreat:RemoveOnDeath()
    return true
end

function modifier_anessix_regreat:DestroyOnExpire()
    return true
end

function modifier_anessix_regreat:OnCreated()
    if not IsServer() then return end
    local base_damege = self:GetAbility():GetSpecialValueFor( "damage" )
    local persent_damage = self:GetAbility():GetSpecialValueFor( "persent_damage" ) * self:GetCaster():GetMaxHealth() / 100
    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = base_damege + persent_damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        damage_flags = 0,
        ability = self:GetAbility()
    })
    local pcf = ParticleManager:CreateParticle("particles/underlords/anessix/anessix_enthrall_buff.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    self:AddParticle(pcf, false, false, -1, false, false)
    local pcf = ParticleManager:CreateParticle("particles/underlords/anessix/anessix_enthrall_target.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    self:AddParticle(pcf, false, false, -1, false, true)
end

function modifier_anessix_regreat:CheckState()
    return {
        [MODIFIER_STATE_PASSIVES_DISABLED] = true
    }
end