
LinkLuaModifier("modifier_aghanim_mad_siled", "heroes/aghanim/aghanim_mad_siled", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_mad_siled_fear", "heroes/aghanim/aghanim_mad_siled", LUA_MODIFIER_MOTION_NONE )

aghanim_mad_siled = class({})

function aghanim_mad_siled:Precache(context)
    PrecacheResource("particle", "particles/aghanim_hedhehohg.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_muerta/muerta_spell_fear_debuff.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_muerta/muerta_spell_fear_debuff_status.vpcf", context)
    PrecacheResource("soundfile", "soundevents/custom_sounds.vsndevts", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_items.vsndevts", context)
end

function aghanim_mad_siled:OnSpellStart()
    if not IsServer() then return end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_mad_siled", {duration = self:GetSpecialValueFor("duration")})
    self:GetCaster():EmitSound("Birzha.Ostrie")
end

modifier_aghanim_mad_siled = class({})

function modifier_aghanim_mad_siled:GetTexture() return "aghanim_siled" end

function modifier_aghanim_mad_siled:OnCreated()
    self.dmg = self:GetAbility():GetSpecialValueFor("damage_return")
    self.dur = self:GetAbility():GetSpecialValueFor("duration")
    self.movespeed = self:GetAbility():GetSpecialValueFor("movespeed")
    local particle = ParticleManager:CreateParticle("particles/aghanim_hedhehohg.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(particle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    self:AddParticle(particle, false, false, -1, false, false)
end

function modifier_aghanim_mad_siled:OnDestroy()

end

function modifier_aghanim_mad_siled:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_aghanim_mad_siled:GetModifierMoveSpeedBonus_Percentage()
    return self.movespeed
end

function modifier_aghanim_mad_siled:OnTakeDamage(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    if params.attacker == self:GetParent() then return end
    if params.attacker:IsMagicImmune() then return end
    params.attacker:EmitSound("Birzha.OstrieFear")
    params.attacker:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_mad_siled_fear", {duration = self.dur, x = self:GetCaster():GetAbsOrigin().x, y = self:GetCaster():GetAbsOrigin().y})
    local attacker = params.attacker
    local target = params.unit
    local original_damage = params.original_damage
    local damage_type = params.damage_type
    local damage_flags = params.damage_flags
    if params.unit == self:GetParent() and not params.attacker:IsBuilding() and params.attacker:GetTeamNumber() ~= self:GetParent():GetTeamNumber() and bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) ~= DOTA_DAMAGE_FLAG_HPLOSS and bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) ~= DOTA_DAMAGE_FLAG_REFLECTION then  
        EmitSoundOnClient("DOTA_Item.BladeMail.Damage", params.attacker:GetPlayerOwner())
        ApplyDamage({ victim = params.attacker, damage = params.original_damage / 100 * self.dmg, damage_type = params.damage_type, damage_flags = DOTA_DAMAGE_FLAG_REFLECTION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION, attacker = self:GetParent(), ability = self:GetAbility() })
    end
end

modifier_aghanim_mad_siled_fear = class({})

function modifier_aghanim_mad_siled_fear:GetTexture() return "aghanim_siled" end

function modifier_aghanim_mad_siled_fear:OnCreated(data)
    if not IsServer() then return end

    local vector = Vector(data.x, data.y, 0)

    local pos = (self:GetParent():GetAbsOrigin() - vector)
    pos.z = 0
    pos = pos:Normalized()

    self.position = self:GetParent():GetAbsOrigin() + pos * 500

    if not self:GetParent():IsHero() then
        self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_disarmed", {duration = 0.1})
        self:GetParent():SetAggroTarget(nil)
    end

    self:GetParent():MoveToPosition( self.position )
end

function modifier_aghanim_mad_siled_fear:OnIntervalThink()
    if not IsServer() then return end
    self:GetParent():MoveToPosition( self.position )
end

function modifier_aghanim_mad_siled_fear:GetEffectName()
    return "particles/units/heroes/hero_muerta/muerta_spell_fear_debuff.vpcf"
end

function modifier_aghanim_mad_siled_fear:StatusEffectPriority()
    return 10
end

function modifier_aghanim_mad_siled_fear:GetStatusEffectName()
    return "particles/units/heroes/hero_muerta/muerta_spell_fear_debuff_status.vpcf"
end

function modifier_aghanim_mad_siled_fear:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_aghanim_mad_siled_fear:CheckState()
    local state = 
    {
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_FEARED] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_SILENCED] = true,
    }
    return state
end

function modifier_aghanim_mad_siled_fear:OnDestroy()
    if not IsServer() then return end
    self:GetParent():Stop()
end
