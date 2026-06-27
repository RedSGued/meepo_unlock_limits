
LinkLuaModifier("modifier_aghanim_mech_sword", "heroes/aghanim/aghanim_mech_sword", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_mech_sword_buff", "heroes/aghanim/aghanim_mech_sword", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_mech_sword_armor_buff", "heroes/aghanim/aghanim_mech_sword", LUA_MODIFIER_MOTION_NONE )

aghanim_mech_sword = class({})

function aghanim_mech_sword:Precache(context)
    PrecacheResource("particle", "particles/aghs_bash.vpcf", context)
    PrecacheResource("particle", "particles/aghs_crit.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_mars.vsndevts", context)
end

function aghanim_mech_sword:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    local radius = self:GetSpecialValueFor("radius") + self:GetCaster():GetCastRangeBonus()
    local angle = self:GetSpecialValueFor("angle") / 2
    local duration = self:GetSpecialValueFor("knockback_duration")
    local distance = self:GetSpecialValueFor("knockback_distance")

    local enemies = FindUnitsInRadius( caster:GetTeamNumber(), caster:GetOrigin(), nil, radius,  DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,  DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false )

    local buff = caster:AddNewModifier( caster, self, "modifier_aghanim_mech_sword", {})

    local origin = caster:GetOrigin()
    local cast_direction = (point-origin):Normalized()
    local cast_angle = VectorToAngles( cast_direction ).y

    local caught = false
    for _,enemy in pairs(enemies) do
        local enemy_direction = (enemy:GetOrigin() - origin):Normalized()
        local enemy_angle = VectorToAngles( enemy_direction ).y
        local angle_diff = math.abs( AngleDiff( cast_angle, enemy_angle ) )
        if angle_diff<=angle then
            caster:PerformAttack( enemy, true, true, true, true, false, false, true)
            caught = true
            self:PlayEffects2( enemy, origin, cast_direction )
            local modifier_aghanim_mech_sword_buff = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_mech_sword_buff", {duration = self:GetSpecialValueFor("activity_duration")})

            if enemy:IsHero() then
                modifier_aghanim_mech_sword_buff:SetStackCount(modifier_aghanim_mech_sword_buff:GetStackCount() + self:GetSpecialValueFor("bonus_damage_hero"))

                local modifier_aghanim_mech_sword_armor_buff = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_mech_sword_armor_buff", {duration = self:GetSpecialValueFor("activity_duration")})
                modifier_aghanim_mech_sword_armor_buff:SetStackCount(modifier_aghanim_mech_sword_armor_buff:GetStackCount() + self:GetSpecialValueFor("bonus_armor"))
            else
                modifier_aghanim_mech_sword_buff:SetStackCount(modifier_aghanim_mech_sword_buff:GetStackCount() + self:GetSpecialValueFor("bonus_damage_creep"))
            end
        end
    end

    buff:Destroy()

    self:PlayEffects1( caught, (point-origin):Normalized() )
end

function aghanim_mech_sword:PlayEffects1( caught, direction )
    local particle_cast = "particles/aghs_bash.vpcf"
    local sound_cast = "Hero_Mars.Shield.Cast"
    if not caught then
        local sound_cast = "Hero_Mars.Shield.Cast.Small"
    end
    local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_WORLDORIGIN, self:GetCaster() )
    ParticleManager:SetParticleControl( effect_cast, 0, self:GetCaster():GetOrigin() )
    ParticleManager:SetParticleControlForward( effect_cast, 0, direction )
    ParticleManager:ReleaseParticleIndex( effect_cast )
    EmitSoundOnLocationWithCaster( self:GetCaster():GetOrigin(), sound_cast, self:GetCaster() )
end

function aghanim_mech_sword:PlayEffects2( target, origin, direction )
    local particle_cast = "particles/aghs_crit.vpcf"
    local sound_cast = "Hero_Mars.Shield.Crit"
    local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_WORLDORIGIN, target )
    ParticleManager:SetParticleControl( effect_cast, 0, target:GetOrigin() )
    ParticleManager:SetParticleControl( effect_cast, 1, target:GetOrigin() )
    ParticleManager:SetParticleControlForward( effect_cast, 1, direction )
    ParticleManager:ReleaseParticleIndex( effect_cast )
    EmitSoundOn( sound_cast, target )
end

modifier_aghanim_mech_sword_buff = class({})
function modifier_aghanim_mech_sword_buff:GetTexture() return "aghanim_sword" end
function modifier_aghanim_mech_sword_buff:IsPurgable() return false end

function modifier_aghanim_mech_sword_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE
    }
end

function modifier_aghanim_mech_sword_buff:GetModifierPreAttack_BonusDamage()
    return self:GetStackCount()
end

modifier_aghanim_mech_sword_armor_buff = class({})
function modifier_aghanim_mech_sword_armor_buff:GetTexture() return "aghanim_sword" end
function modifier_aghanim_mech_sword_armor_buff:IsPurgable() return false end

function modifier_aghanim_mech_sword_armor_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_aghanim_mech_sword_armor_buff:GetModifierPhysicalArmorBonus()
    return self:GetStackCount()
end

modifier_aghanim_mech_sword = class({})

function modifier_aghanim_mech_sword:IsHidden()
    return true
end

function modifier_aghanim_mech_sword:IsDebuff()
    return false
end

function modifier_aghanim_mech_sword:IsPurgable()
    return false
end

function modifier_aghanim_mech_sword:OnCreated( kv )
    self.bonus_crit = self:GetAbility():GetSpecialValueFor( "crit_mult" )
    self.bonus_damage = self:GetCaster():GetMaxMana() / 100 * self.bonus_crit
end

function modifier_aghanim_mech_sword:DeclareFunctions()
    local funcs = {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE
    }

    return funcs
end

function modifier_aghanim_mech_sword:GetModifierPreAttack_BonusDamage()
    if IsClient() then
        return 0
    end
    return self.bonus_damage
end
