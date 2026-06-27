
LinkLuaModifier("modifier_aghanim_mad_wrench", "heroes/aghanim/aghanim_mad_wrench_buff", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_mad_wrench_buff", "heroes/aghanim/aghanim_mad_wrench_buff", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_mad_wrench_pull", "heroes/aghanim/aghanim_mad_wrench_buff", LUA_MODIFIER_MOTION_BOTH )

aghanim_mad_wrench = class({})

function aghanim_mad_wrench:Precache(context)
    PrecacheResource("particle", "particles/aghanim_wrength_chainpair.vpcf", context)
    PrecacheResource("particle", "particles/dddd_chain.vpcf", context)
    PrecacheResource("soundfile", "soundevents/custom_sounds.vsndevts", context)
end

function aghanim_mad_wrench:OnSpellStart()
    if not IsServer() then return end
    local point = self:GetCursorPosition()
    local distance = self:GetSpecialValueFor("range") + self:GetCaster():GetCastRangeBonus()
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
        EffectName = "particles/dddd_chain.vpcf",
        fDistance = distance,
        fStartRadius = 100,
        fEndRadius = 100,
        vVelocity = direction * 1200,
        iSourceAttachment   = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1,
        bHasFrontalCone = false,
        bReplaceExisting = false,
        bProvidesVision = false,
        ExtraData = {}
    }

    self:GetCaster():EmitSound("Birzha.EmberChain")

    ProjectileManager:CreateLinearProjectile(info)
end

function aghanim_mad_wrench:OnProjectileHit_ExtraData(target, vLocation, table)
    if target ~= nil then
        target:AddNewModifier(self:GetCaster(), self, "modifier_aghanim_mad_wrench", {duration = self:GetSpecialValueFor("duration")})
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_mad_wrench_buff", {duration = self:GetSpecialValueFor("duration"), target = target:entindex()})
        return true
    end
end