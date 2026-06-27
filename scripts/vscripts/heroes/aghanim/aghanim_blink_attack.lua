LinkLuaModifier("modifier_aghanim_blink_attack_debuff", "heroes/aghanim/aghanim_blink_attack", LUA_MODIFIER_MOTION_NONE )

aghanim_blink_attack = class({})

function aghanim_blink_attack:Precache(context)
    PrecacheResource("particle", "particles/creatures/aghanim/aghanim_stomp_magical.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_elder_titan.vsndevts", context)
end

function aghanim_blink_attack:OnSpellStart()
    if not IsServer() then return end
    local radius = self:GetSpecialValueFor("radius")
    local damage = self:GetSpecialValueFor("damage")
    local duration = self:GetSpecialValueFor("duration")
    local point = self:GetCaster():GetAbsOrigin()
    local aghanim_blink_cast = self:GetCaster():FindAbilityByName("aghanim_blink_cast")
    if aghanim_blink_cast then
        point = aghanim_blink_cast.point
    end

    local nFXCastIndex = ParticleManager:CreateParticle( "particles/creatures/aghanim/aghanim_stomp_magical.vpcf", PATTACH_WORLDORIGIN, self:GetCaster() )
    ParticleManager:SetParticleControl( nFXCastIndex, 0, point )
    ParticleManager:SetParticleControl( nFXCastIndex, 1, Vector( radius, radius, radius ) )
    ParticleManager:ReleaseParticleIndex( nFXCastIndex )

    EmitSoundOn( "Hero_ElderTitan.EchoStomp", self:GetCaster() )

    local enemies = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), point, self:GetCaster(), radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
    for _,enemy in pairs( enemies ) do
        if enemy ~= nil and enemy:IsInvulnerable() == false then
            local damageInfo = 
            {
                victim = enemy,
                attacker = self:GetCaster(),
                damage = damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                ability = self,
            }
            ApplyDamage( damageInfo )
            enemy:AddNewModifier( self:GetCaster(), self, "modifier_aghanim_blink_attack_debuff", { duration = duration * (1 - enemy:GetStatusResistance()) } )
            if self:GetCaster():HasShard() then
                enemy:AddNewModifier( self:GetCaster(), self, "modifier_aghanim_blink_attack_debuff", { duration = (duration + self:GetSpecialValueFor("stun_shard")) * (1 - enemy:GetStatusResistance()) } )
                enemy:AddNewModifier( self:GetCaster(), self, "modifier_stunned", { duration = self:GetSpecialValueFor("stun_shard") * (1 - enemy:GetStatusResistance()) } )
            else
                enemy:AddNewModifier( self:GetCaster(), self, "modifier_aghanim_blink_attack_debuff", { duration = duration * (1 - enemy:GetStatusResistance()) } )
            end
        end
    end

    enemies = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), point, self:GetCaster(), radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, 0, 0, false )
    for _,enemy in pairs( enemies ) do
        if enemy ~= nil and enemy:IsInvulnerable() == false then
            local direciton = (point - enemy:GetAbsOrigin())
            local dlina = direciton:Length2D()
            direciton.z = 0
            direciton = direciton:Normalized()

            local knockback = enemy:AddNewModifier(
                self:GetCaster(),
                self,
                "modifier_generic_knockback_lua_aghanim",
                {
                    direction_x = direciton.x,
                    direction_y = direciton.y,
                    height = 50,
                    distance = dlina - 75,
                    duration = 0.2,
                }
            )
            local callback = function( bInterrupted )
                FindClearSpaceForUnit( enemy, enemy:GetAbsOrigin(), true )
            end
        end
    end

    self:GetCaster():RemoveModifierByName("modifier_aghanim_blink_attack")
end

modifier_aghanim_blink_attack_debuff = class({})

function modifier_aghanim_blink_attack_debuff:GetTexture() return "blink_attack" end

function modifier_aghanim_blink_attack_debuff:OnCreated()
    self.slow = self:GetAbility():GetSpecialValueFor("slow")
end

function modifier_aghanim_blink_attack_debuff:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
    }
end

function modifier_aghanim_blink_attack_debuff:GetModifierMoveSpeedBonus_Percentage()
    return self.slow
end
