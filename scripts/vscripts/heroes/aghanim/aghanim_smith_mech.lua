
LinkLuaModifier("modifier_aghanim_smith_mech", "heroes/aghanim/aghanim_smith_mech", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_smith_mech_mini", "heroes/aghanim/aghanim_smith_mech", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_smith_mech_boom", "heroes/aghanim/aghanim_smith_mech", LUA_MODIFIER_MOTION_NONE )

aghanim_smith_mech = class({})

function aghanim_smith_mech:Precache(context)
    PrecacheResource("particle", "particles/aghs_cast_range_debuff.vpcf", context)
    PrecacheResource("particle", "particles/aghs_mech_tr.vpcf", context)
    PrecacheResource("particle", "particles/shard/tinker_mech.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_techies/techies_remote_cart_explode.vpcf", context)
    PrecacheResource("soundfile", "soundevents/custom_sounds.vsndevts", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_techies.vsndevts", context)
end

function aghanim_smith_mech:OnSpellStart()
    if not IsServer() then return end
    local point = self:GetCursorPosition()
    local distance = self:GetSpecialValueFor("distance") + self:GetCaster():GetCastRangeBonus()
    local spawnPos = self:GetCaster():GetOrigin()

    local direction = point-self:GetCaster():GetAbsOrigin()
    direction.z = 0
    direction = direction:Normalized()

    local info = 
    {
        Source = self:GetCaster(),
        Ability = self,
        vSpawnOrigin = self:GetCaster():GetAttachmentOrigin(self:GetCaster():ScriptLookupAttachment("attach_staff_fx")),
        bDeleteOnHit = false,
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
        iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
        iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        EffectName = "particles/shard/tinker_mech.vpcf",
        fDistance = distance,
        fStartRadius = 100,
        fEndRadius = 100,
        vVelocity = direction * 1200,
        iSourceAttachment   = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1,
        bHasFrontalCone = false,
        bReplaceExisting = false,
        bProvidesVision = false,
        ExtraData = {main = 1}
    }

    self:GetCaster():EmitSound("Birzha.MarchTin")

    ProjectileManager:CreateLinearProjectile(info)
end

function aghanim_smith_mech:OnProjectileHit_ExtraData(target, vLocation, table)

    if target == nil then
        EmitSoundOnLocationWithCaster(vLocation, "Birzha.BrokenMach", self:GetCaster())
        local enemies = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), vLocation, nil, self:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
        for _,enemy in pairs( enemies ) do
            ApplyDamage({attacker = self:GetCaster(), victim = enemy, ability = self, damage = self:GetSpecialValueFor("damage"), damage_type = DAMAGE_TYPE_MAGICAL})
        end
    end

    if target ~= nil then
        if table.main == 1 then
            local point = GetGroundPosition(vLocation, nil)
            local enemies = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), target:GetAbsOrigin(), nil, self:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
            target:AddNewModifier(self:GetCaster(), self, "modifier_aghanim_smith_mech_boom", {duration = FrameTime(), type = "big"})
            target:EmitSound("Birzha.MechAttack")

            for _,enemy in pairs( enemies ) do
                if enemy ~= target then
                    local info = 
                    {
                        Target = enemy,
                        vSourceLoc = target:GetAbsOrigin(),
                        Ability = self, 
                        EffectName = "particles/aghs_mech_tr.vpcf",
                        iMoveSpeed = 800,
                        bReplaceExisting = false,
                        bProvidesVision = true,
                        iVisionRadius = 25,
                        iVisionTeamNumber = self:GetCaster():GetTeamNumber(),
                        ExtraData = {main = 0}
                    }

                    ProjectileManager:CreateTrackingProjectile(info)
                end
            end
        end

        if table.main == 0 then
            target:AddNewModifier(self:GetCaster(), self, "modifier_aghanim_smith_mech_boom", {duration = FrameTime(), type = "big"})
        end

        return true
    end
end

modifier_aghanim_smith_mech_boom = class({})

function modifier_aghanim_smith_mech_boom:IsHidden() return true end
function modifier_aghanim_smith_mech_boom:IsPurgeException() return false end
function modifier_aghanim_smith_mech_boom:IsPurgable() return false end

function modifier_aghanim_smith_mech_boom:OnCreated(params)
    if not IsServer() then return end
    self.type = params.type
    self.duration = self:GetAbility():GetSpecialValueFor("duration")
    self.bonus_duration = self:GetAbility():GetSpecialValueFor("duration")
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    self.damage_b = self:GetAbility():GetSpecialValueFor("damage")
    self:StartIntervalThink(1)
    self.timer = 3
    --self.particle = ParticleManager:CreateParticle("particles/aghanim_timerbuff_strength.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    --ParticleManager:SetParticleControl(self.particle, 2, Vector(self.timer, 0, 0))
    --ParticleManager:SetParticleControlEnt(self.particle, 3, self:GetParent(), PATTACH_OVERHEAD_FOLLOW, nil , self:GetParent():GetAbsOrigin(), true )
    --self:AddParticle(self.particle, false, false, -1, false, true)
end

function modifier_aghanim_smith_mech_boom:OnIntervalThink()
    if not IsServer() then return end
    --self.timer = self.timer - 1
    --ParticleManager:SetParticleControl(self.particle, 2, Vector(self.timer, 0, 0))
end

function modifier_aghanim_smith_mech_boom:OnDestroy()
    if not IsServer() then return end
    if self.type == "mini" then
        self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_smith_mech_mini", {duration = self.bonus_duration * (1-self:GetParent():GetStatusResistance())})
        ApplyDamage({attacker = self:GetCaster(), victim = self:GetParent(), ability = self:GetAbility(), damage = self.damage_b, damage_type = DAMAGE_TYPE_MAGICAL})
    else
        self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_smith_mech", {duration = self.duration * (1-self:GetParent():GetStatusResistance())})
        ApplyDamage({attacker = self:GetCaster(), victim = self:GetParent(), ability = self:GetAbility(), damage = self.damage, damage_type = DAMAGE_TYPE_MAGICAL})
    end
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_techies/techies_remote_cart_explode.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    self:GetParent():EmitSound("Hero_Techies.RemoteMine.Detonate")
end

modifier_aghanim_smith_mech = class({})

function modifier_aghanim_smith_mech:OnCreated()
    self.slow = self:GetAbility():GetSpecialValueFor("slow")
    if not IsServer() then return end
    self.cast_anim = self:GetAbility():GetSpecialValueFor("cast_anim")
    local aghs_cast_range_debuff = ParticleManager:CreateParticle("particles/aghs_cast_range_debuff.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(aghs_cast_range_debuff, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(aghs_cast_range_debuff, 1, Vector(255,255,255))
    self:AddParticle(aghs_cast_range_debuff, false, false, -1, false, false)
end

function modifier_aghanim_smith_mech:GetTexture() return "aghanim_mech" end

function modifier_aghanim_smith_mech:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_CASTTIME_PERCENTAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
    }
    return funcs
end

function modifier_aghanim_smith_mech:GetModifierPercentageCasttime()
    return self.cast_anim
end

function modifier_aghanim_smith_mech:GetModifierMoveSpeedBonus_Percentage()
    return self.slow
end

modifier_aghanim_smith_mech_mini = class({})

function modifier_aghanim_smith_mech_mini:OnCreated()
    self.slow = self:GetAbility():GetSpecialValueFor("slow")
    if not IsServer() then return end
    self.cast_anim = self:GetAbility():GetSpecialValueFor("cast_anim_b")
    local aghs_cast_range_debuff = ParticleManager:CreateParticle("particles/aghs_cast_range_debuff.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(aghs_cast_range_debuff, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(aghs_cast_range_debuff, 1, Vector(255,255,255))
    self:AddParticle(aghs_cast_range_debuff, false, false, -1, false, false)
end

function modifier_aghanim_smith_mech_mini:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_CASTTIME_PERCENTAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
    }
    return funcs
end

function modifier_aghanim_smith_mech_mini:GetModifierPercentageCasttime()
    return self.cast_anim
end

function modifier_aghanim_smith_mech_mini:GetModifierMoveSpeedBonus_Percentage()
    return self.slow
end
