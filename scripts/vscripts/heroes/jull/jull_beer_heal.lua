LinkLuaModifier("modifier_jull_beer_heal", "heroes/jull/jull_beer_heal", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_jull_beer_anim", "heroes/jull/jull_beer_heal", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_jull_beer_slow", "heroes/jull/jull_beer_heal", LUA_MODIFIER_MOTION_NONE)

jull_beer_heal = class({})

function jull_beer_heal:Precache(context)
    PrecacheResource( "particle", 'particles/underlords/jull/jull_beeftron.vpcf', context )
    PrecacheResource( "particle", 'particles/units/heroes/hero_brewmaster/brewmaster_cinder_brew_debuff.vpcf', context )
    PrecacheResource( "particle", 'particles/units/heroes/hero_brewmaster/brewmaster_cinder_brew_debuff.vpcf', context )
end

function jull_beer_heal:OnSpellStart()
    if not IsServer() then return end
    self:GetCaster():Purge(false, true, false, false, false)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_jull_beer_heal", {duration = self:GetSpecialValueFor("duration")})
    self:GetCaster():Heal(self:GetSpecialValueFor("heal"), self)
    self:GetCaster():EmitSound("Underlord_Jull.HappyHour_Impact")
    
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_jull_beer_anim", {duration = 2})
    self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_2)
    local particle = ParticleManager:CreateParticle("particles/underlords/jull/jull_beeftron.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControl(particle, 0, self:GetCaster():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 3, self:GetCaster():GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(particle)
end

modifier_jull_beer_heal = class({})

function modifier_jull_beer_heal:GetEffectName()
    return "particles/units/heroes/hero_brewmaster/brewmaster_cinder_brew_debuff.vpcf"
end

function modifier_jull_beer_heal:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_jull_beer_heal:GetModifierMoveSpeedBonus_Percentage()
    return self:GetAbility():GetSpecialValueFor("bonus_movespeed")
end

modifier_jull_beer_anim = class({})
function modifier_jull_beer_anim:IsPurgable() return false end
function modifier_jull_beer_anim:IsHidden() return true end
function modifier_jull_beer_anim:IsPurgeException() return false end
function modifier_jull_beer_anim:CheckState()
    return
    {
        [MODIFIER_STATE_STUNNED] = true,
    }
end
function modifier_jull_beer_anim:IsAura()
    return true
end

function modifier_jull_beer_anim:GetModifierAura()
    return "modifier_jull_beer_slow"
end

function modifier_jull_beer_anim:GetAuraRadius()
    return self:GetAbility():GetSpecialValueFor("radius_slow")
end

function modifier_jull_beer_anim:GetAuraDuration()
    return 0.2
end

function modifier_jull_beer_anim:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_jull_beer_anim:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_jull_beer_anim:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
end

modifier_jull_beer_slow = class({})
function modifier_jull_beer_slow:OnCreated()
    self.slow = 0
    self.start = true
    self.time = 0
    self.slow_max = self:GetAbility():GetSpecialValueFor("slow")
    self:StartIntervalThink(FrameTime())
end
function modifier_jull_beer_slow:OnIntervalThink()
    self.time = self.time + FrameTime()
    if self.time >= 1.5 then
        self.start = false
    end
    if self.start then
        self.slow = math.max(self.slow + (self.slow_max * FrameTime()), self.slow_max)
    else
        self.slow = math.min(self.slow - (self.slow_max * FrameTime()), 0)
    end
end
function modifier_jull_beer_slow:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_jull_beer_slow:GetModifierMoveSpeedBonus_Percentage()
    return self.slow
end

function modifier_jull_beer_slow:GetEffectName()
    return "particles/units/heroes/hero_brewmaster/brewmaster_cinder_brew_debuff.vpcf"
end