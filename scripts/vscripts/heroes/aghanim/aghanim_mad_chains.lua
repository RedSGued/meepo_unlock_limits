
LinkLuaModifier("modifier_aghanim_mad_chains_rooted", "heroes/aghanim/aghanim_mad_chains", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_mad_chains_cast", "heroes/aghanim/aghanim_mad_chains", LUA_MODIFIER_MOTION_NONE )

aghanim_mad_chains = class({})

function aghanim_mad_chains:Precache(context)
    PrecacheResource("particle", "particles/aghanim_blood.vpcf", context)
    PrecacheResource("particle", "particles/aghanim_lesh_tormented.vpcf", context)
    PrecacheResource("particle", "particles/status_fx/status_effect_rupture.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_leshrac/leshrac_split_earth_aoe.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_leshrac.vsndevts", context)
end

function aghanim_mad_chains:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function aghanim_mad_chains:OnSpellStart()
    if not IsServer() then return end
    if self:GetCaster():HasScepter() then
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_invul_scepter", {duration = 2})
    end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_mad_chains_cast", {duration = 2})
end

modifier_aghanim_mad_chains_cast = class({})
function modifier_aghanim_mad_chains_cast:IsHidden() return false end
function modifier_aghanim_mad_chains_cast:IsPurgable() return false end
function modifier_aghanim_mad_chains_cast:IsPurgeException() return false end

function modifier_aghanim_mad_chains_cast:OnCreated()
    if not IsServer() then return end
    self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_4)
    local radius = self:GetAbility():GetSpecialValueFor("radius")
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_leshrac/leshrac_split_earth_aoe.vpcf", PATTACH_WORLDORIGIN, self:GetParent())
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, Vector(radius,radius,radius))
    self:AddParticle(particle, false, false, -1, false, false)
end

function modifier_aghanim_mad_chains_cast:CheckState()
    local state = {}
    state =
    { 
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_MUTED] = true,
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
    }
    return state
end

function modifier_aghanim_mad_chains_cast:OnDestroy()
    if not IsServer() then return end
    self:GetCaster():FadeGesture(ACT_DOTA_CAST_ABILITY_4)

    local stun_duration = self:GetAbility():GetSpecialValueFor("stun_duration")
    local bonus_stun_mana = self:GetAbility():GetSpecialValueFor("bonus_stun_mana")
    local bonus_stun = self:GetAbility():GetSpecialValueFor("bonus_stun")
    bonus_stun_mana = math.max(bonus_stun_mana, 200)

    if true then
        local mana = self:GetCaster():GetMaxMana() / bonus_stun_mana
        stun_duration = stun_duration + (bonus_stun * mana)
    end

    local radius = self:GetAbility():GetSpecialValueFor("radius")
    local damage = self:GetAbility():GetSpecialValueFor("damage")
    local duration = self:GetAbility():GetSpecialValueFor("duration")
    local tick_damage = self:GetAbility():GetSpecialValueFor("tick_damage")
    local tick_mana = self:GetAbility():GetSpecialValueFor("tick_mana")

    local point = self:GetCaster():GetAbsOrigin()

    local effect_cast = ParticleManager:CreateParticle( "particles/aghanim_lesh_tormented.vpcf", PATTACH_WORLDORIGIN, self:GetCaster() )
    ParticleManager:SetParticleControl( effect_cast, 0, point )
    ParticleManager:SetParticleControl( effect_cast, 1, Vector( radius, 0, 0 ) )
    ParticleManager:ReleaseParticleIndex( effect_cast )
    EmitSoundOnLocationWithCaster( point, "Hero_Leshrac.Split_Earth", self:GetCaster() )

    local enemies = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), point, self:GetCaster(), radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, 0, 0, false )
    local creeps = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), point, self:GetCaster(), radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC, 0, 0, false )

    for _,enemy in pairs( enemies ) do
        ApplyDamage({attacker = self:GetCaster(), victim = enemy, ability = self:GetAbility(), damage = damage, damage_type = DAMAGE_TYPE_MAGICAL})
        enemy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_stunned", {duration = stun_duration * (1 - enemy:GetStatusResistance())})
        enemy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_mad_chains_rooted", {duration = duration})
    end

    for _,creep in pairs( creeps ) do
        ApplyDamage({attacker = self:GetCaster(), victim = creep, ability = self:GetAbility(), damage = damage, damage_type = DAMAGE_TYPE_MAGICAL})
        creep:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_stunned", {duration = stun_duration * (1 - creep:GetStatusResistance())})
        creep:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_mad_chains_rooted", {duration = duration})
    end

    local modifier_aghanim_change_style_main_mad = self:GetCaster():FindModifierByName("modifier_aghanim_change_style_main_mad")
    if modifier_aghanim_change_style_main_mad then
        modifier_aghanim_change_style_main_mad.cooldown = #enemies
    end

    self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_remove_aghanim_styles_add", {duration = 0.5})
end

modifier_aghanim_mad_chains_rooted = class({})

function modifier_aghanim_mad_chains_rooted:GetTexture() return "aghanim_chains" end

function modifier_aghanim_mad_chains_rooted:IsPurgable() return false end
function modifier_aghanim_mad_chains_rooted:IsPurgeException() return false end

function modifier_aghanim_mad_chains_rooted:OnCreated()
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("particles/aghanim_blood.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(particle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    self:AddParticle(particle, false, false, -1, false, false)
    self.tick_damage = self:GetAbility():GetSpecialValueFor("tick_damage")
    self:StartIntervalThink(0.7)
end

function modifier_aghanim_mad_chains_rooted:GetStatusEffectName()
    return "particles/status_fx/status_effect_rupture.vpcf"
end

function modifier_aghanim_mad_chains_rooted:StatusEffectPriority()
    return 500
end

function modifier_aghanim_mad_chains_rooted:OnIntervalThink()
    if not IsServer() then return end
    local damage = self.tick_damage
    ApplyDamage({attacker = self:GetCaster(), victim = self:GetParent(), ability = self:GetAbility(), damage = damage, damage_type = DAMAGE_TYPE_MAGICAL})
end
