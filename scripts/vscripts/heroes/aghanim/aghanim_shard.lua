LinkLuaModifier("modifier_aghanim_shard_debuff", "heroes/aghanim/aghanim_shard", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_shard_debuff_crystal", "heroes/aghanim/aghanim_shard", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_shard_buff", "heroes/aghanim/aghanim_shard", LUA_MODIFIER_MOTION_NONE )

aghanim_ability_shard = class({})

function aghanim_ability_shard:Precache( context )
    PrecacheResource( "particle", "particles/shard/aghanim_crystal_attack.vpcf", context )
    PrecacheResource( "particle", "particles/creatures/aghanim/aghanim_crystal_attack_impact.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_winter_wyvern/wyvern_splinter_blast.vpcf", context )
    PrecacheResource( "particle", "particles/crystal_debuff_impact.vpcf", context )
    PrecacheResource( "soundfile", "soundevents/game_sounds_heroes/game_sounds_tinker.vsndevts", context )
    PrecacheResource( "soundfile", "soundevents/game_sounds_heroes/game_sounds_winter_wyvern.vsndevts", context )
end

function aghanim_ability_shard:GetIntrinsicModifierName()
    return "modifier_aghanim_shard_buff"
end

function aghanim_ability_shard:OnSpellStart()
    if not IsServer() then return end
    local point = self:GetCursorPosition()
    local distance = self:GetSpecialValueFor("max_distance") + self:GetCaster():GetCastRangeBonus()
    local spawnPos = self:GetCaster():GetOrigin()
    local direction = point-self:GetCaster():GetAbsOrigin()
    direction.z = 0
    direction = direction:Normalized()
    self:GetCaster():EmitSound("Hero_Winter_Wyvern.SplinterBlast.Cast")
    local point_start = self:GetCaster():GetAttachmentOrigin(self:GetCaster():ScriptLookupAttachment("attach_staff_fx"))
    local info = 
    {
        Source = self:GetCaster(),
        Ability = self,
        vSpawnOrigin = self:GetCaster():GetAbsOrigin(),
        bDeleteOnHit = false,
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
        iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
        iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        EffectName = "particles/shard/aghanim_crystal_attack.vpcf",
        fDistance = distance,
        fStartRadius = 105,
        fEndRadius = 105,
        vVelocity = direction * 900,
        iSourceAttachment   = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1,
        bHasFrontalCone = false,
        bReplaceExisting = false,
        bProvidesVision = false,
        ExtraData = {main = 1}
    }
    ProjectileManager:CreateLinearProjectile(info)
end

function aghanim_ability_shard:OnProjectileHit_ExtraData(target, vLocation, table)
    if target ~= nil then
        if table.main == 1 then
            local point = GetGroundPosition(vLocation, nil)
            local particle = ParticleManager:CreateParticle("particles/creatures/aghanim/aghanim_crystal_attack_impact.vpcf", PATTACH_WORLDORIGIN, nil)
            ParticleManager:SetParticleControl(particle, 0, point)
            ParticleManager:ReleaseParticleIndex(particle)
            EmitSoundOnLocationWithCaster(point, "Hero_Winter_Wyvern.SplinterBlast.Splinter", self:GetCaster())
            local enemies = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), target:GetAbsOrigin(), nil, self:GetSpecialValueFor("radius_dmg"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
            for _,enemy in pairs( enemies ) do
                local info = 
                {
                    Target = enemy,
                    vSourceLoc = target:GetAbsOrigin(),
                    Ability = self, 
                    EffectName = "particles/units/heroes/hero_winter_wyvern/wyvern_splinter_blast.vpcf",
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
        if table.main == 0 then
            local damage = self:GetSpecialValueFor("damage")
            target:EmitSound("Hero_Winter_Wyvern.SplinterBlast.Target")
            if target:HasModifier("modifier_aghanim_shard_debuff_crystal") then
                damage = damage + self:GetSpecialValueFor("bonus_damage")
            end
            target:AddNewModifier(self:GetCaster(), self, "modifier_aghanim_shard_debuff_crystal", {duration = self:GetSpecialValueFor("crystal_duration") * (1-target:GetStatusResistance())})
            local heal_reduction = self:GetSpecialValueFor("heal_reduction")
            local heal_reduction_duration = self:GetSpecialValueFor("heal_reduction_duration")
            if heal_reduction > 0 then
                target:AddNewModifier( self:GetCaster(), self, "modifier_aghanim_shard_debuff", { duration = heal_reduction_duration * (1 - target:GetStatusResistance()) } )
            end
            ApplyDamage({attacker = self:GetCaster(), victim = target, ability = self, damage = damage, damage_type = DAMAGE_TYPE_MAGICAL})
        end
        return true
    end
    if target == nil then
        if table.main == 1 then
            local point = GetGroundPosition(vLocation, nil)
            local particle = ParticleManager:CreateParticle("particles/creatures/aghanim/aghanim_crystal_attack_impact.vpcf", PATTACH_WORLDORIGIN, nil)
            ParticleManager:SetParticleControl(particle, 0, point)
            ParticleManager:ReleaseParticleIndex(particle)
            EmitSoundOnLocationWithCaster(point, "Hero_Winter_Wyvern.SplinterBlast.Splinter", self:GetCaster())
            local enemies = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), point, nil, self:GetSpecialValueFor("radius_dmg"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
            for _,enemy in pairs( enemies ) do
                local info = 
                {
                    vSourceLoc = point,
                    Target = enemy,
                    Ability = self, 
                    EffectName = "particles/units/heroes/hero_winter_wyvern/wyvern_splinter_blast.vpcf",
                    iMoveSpeed = 800,
                    bReplaceExisting = false,
                    bProvidesVision = true,
                    iVisionRadius = 25,
                    iVisionTeamNumber = self:GetCaster():GetTeamNumber(),
                    ExtraData = {main = 0}
                }
                EmitSoundOnLocationWithCaster(point, "Hero_Winter_Wyvern.SplinterBlast.Splinter", self:GetCaster())
                ProjectileManager:CreateTrackingProjectile(info)
            end
        end
    end
end

modifier_aghanim_shard_buff = class({})
function modifier_aghanim_shard_buff:IsHidden() return true end
function modifier_aghanim_shard_buff:IsPurgable() return false end
function modifier_aghanim_shard_buff:IsPurgeException() return false end

function modifier_aghanim_shard_buff:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_AVOID_DAMAGE
    }
end

function modifier_aghanim_shard_buff:GetModifierAvoidDamage(params)
    if not IsServer() then return end
    if params.attacker:HasModifier("modifier_aghanim_shard_debuff_crystal") and params.inflictor ~= nil then
        local modifier_aghanim_shard_debuff_crystal = params.attacker:FindModifierByName("modifier_aghanim_shard_debuff_crystal")
        if modifier_aghanim_shard_debuff_crystal and modifier_aghanim_shard_debuff_crystal:GetStackCount() <= 0 then
            params.attacker:RemoveModifierByName("modifier_aghanim_shard_debuff_crystal")
        end
        local nFXIndex = ParticleManager:CreateParticle( "particles/crystal_debuff_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
        ParticleManager:SetParticleControl(nFXIndex, 0, self:GetParent():GetAbsOrigin())
        ParticleManager:ReleaseParticleIndex( nFXIndex )
        self:GetCaster():EmitSound("Hero_Tinker.Warp.Target")
        params.attacker:EmitSound("Hero_Tinker.Warp.Target")
        return 1
    end
end

modifier_aghanim_shard_debuff_crystal = class({})
function modifier_aghanim_shard_debuff_crystal:IsHidden() return self:GetStackCount() == 0 end
function modifier_aghanim_shard_debuff_crystal:GetTexture() return "shard_debuff" end
function modifier_aghanim_shard_debuff_crystal:OnCreated()
    if not IsServer() then return end
    self:SetStackCount(1)
end

function modifier_aghanim_shard_debuff_crystal:OnRefresh()
    if not IsServer() then return end
    local AbilityCharges = self:GetAbility():GetSpecialValueFor("AbilityCharges")
    if AbilityCharges > 1 then
        self:IncrementStackCount()
    end
end

function modifier_aghanim_shard_debuff_crystal:CustomOnAbilityFullyCast( params )
    if not IsServer() then return end
    local hAbility = params.ability
    if hAbility == nil or not ( hAbility:GetCaster() == self:GetParent() ) then
        return 0
    end
    if hAbility:IsItem() then 
        return 0
    end
    self:DecrementStackCount()
    if self:GetStackCount() <= 0 then
        self:SetDuration(2, false)
    end
end

modifier_aghanim_shard_debuff = class({})

function modifier_aghanim_shard_debuff:OnCreated()
    self.heal_reduction = self:GetAbility():GetSpecialValueFor("heal_reduction")
    if not IsServer() then return end
    self:SetStackCount(1)
end

function modifier_aghanim_shard_debuff:OnRefresh()
    if not IsServer() then return end
    local heal_reduction_max = self:GetAbility():GetSpecialValueFor("heal_reduction_max")
    if heal_reduction_max > 0 and self:GetStackCount() < heal_reduction_max then
        self:IncrementStackCount()
    end
end

function modifier_aghanim_shard_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
        MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_LIFESTEAL_AMPLIFY_PERCENTAGE,
    }
end

function modifier_aghanim_shard_debuff:GetModifierLifestealRegenAmplify_Percentage()
    return self.heal_reduction * self:GetStackCount()
end

function modifier_aghanim_shard_debuff:GetModifierHealAmplify_PercentageTarget()
    return self.heal_reduction * self:GetStackCount()
end

function modifier_aghanim_shard_debuff:GetModifierHPRegenAmplify_Percentage()
    return self.heal_reduction * self:GetStackCount()
end