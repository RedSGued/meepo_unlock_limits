
LinkLuaModifier("modifier_aghanim_puddle", "heroes/aghanim/aghanim_puddle", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_puddle_aura", "heroes/aghanim/aghanim_puddle", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_puddle_buff", "heroes/aghanim/aghanim_puddle", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_puddle_debuff", "heroes/aghanim/aghanim_puddle", LUA_MODIFIER_MOTION_NONE )

aghanim_puddle = class({})

function aghanim_puddle:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_slardar/slardar_water_puddle.vpcf", context)
    PrecacheResource("soundfile", "soundevents/custom_sounds.vsndevts", context)
end

function aghanim_puddle:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function aghanim_puddle:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    local duration = self:GetSpecialValueFor( "duration" )
    CreateModifierThinker( caster, self, "modifier_aghanim_puddle", { duration = duration }, point, caster:GetTeamNumber(), false ) 
end

modifier_aghanim_puddle = class({})

function modifier_aghanim_puddle:IsPurgable()
    return false
end

function modifier_aghanim_puddle:OnCreated()
    if not IsServer() then return end
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_slardar/slardar_water_puddle.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, Vector(self.radius,1,1))
    self:AddParticle(particle, false, false, -1, false, false)
    self:GetParent():EmitSound("Birzha.WaterKunkka")
end

function modifier_aghanim_puddle:IsAura()
    return true
end

function modifier_aghanim_puddle:GetModifierAura()
    return "modifier_aghanim_puddle_aura"
end

function modifier_aghanim_puddle:GetAuraRadius()
    return self.radius
end

function modifier_aghanim_puddle:GetAuraDuration()
    return 0
end

function modifier_aghanim_puddle:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_BOTH
end

function modifier_aghanim_puddle:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_aghanim_puddle:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
end

modifier_aghanim_puddle_aura = class({})

function modifier_aghanim_puddle_aura:IsPurgable()
    return false
end

function modifier_aghanim_puddle_aura:IsHidden()
    return true
end

function modifier_aghanim_puddle_aura:OnCreated()
    if not IsServer() then return end
    if self:GetParent():GetTeamNumber() == self:GetCaster():GetTeamNumber() then
        self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_puddle_buff", {duration = self:GetAbility():GetSpecialValueFor("buff_duration")})
    else
        self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_puddle_debuff", {duration = 2})
    end
    self:StartIntervalThink(0.1)
end

function modifier_aghanim_puddle_aura:OnIntervalThink()
    if not IsServer() then return end
    if self:GetParent():GetTeamNumber() == self:GetCaster():GetTeamNumber() then
        self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_puddle_buff", {duration = self:GetAbility():GetSpecialValueFor("buff_duration")})
    else
        self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_puddle_debuff", {duration = 2})
    end
end

modifier_aghanim_puddle_buff = class({})

function modifier_aghanim_puddle_buff:GetTexture() return "aghanim_puddle" end

function modifier_aghanim_puddle_buff:OnCreated()
    self.attack_speed = self:GetAbility():GetSpecialValueFor("attackspeed")
    self.movespeed = self:GetAbility():GetSpecialValueFor("movespeed")
end

function modifier_aghanim_puddle_buff:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_aghanim_puddle_buff:GetModifierAttackSpeedBonus_Constant()
    return self.attack_speed
end

function modifier_aghanim_puddle_buff:GetModifierMoveSpeedBonus_Percentage()
    return self.movespeed
end

modifier_aghanim_puddle_debuff = class({})

function modifier_aghanim_puddle_debuff:GetTexture()
    return "aghanim_puddle"
end

function modifier_aghanim_puddle_debuff:OnCreated()
    self.slow = self:GetAbility():GetSpecialValueFor("slow")
end

function modifier_aghanim_puddle_debuff:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_aghanim_puddle_debuff:GetModifierMoveSpeedBonus_Percentage()
    return self.slow
end
