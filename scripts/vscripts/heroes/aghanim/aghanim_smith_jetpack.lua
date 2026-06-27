
LinkLuaModifier("modifier_aghanim_smith_jetpack", "heroes/aghanim/aghanim_smith_jetpack", LUA_MODIFIER_MOTION_NONE )

aghanim_smith_jetpack = class({})

function aghanim_smith_jetpack:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_rattletrap/rattletrap_jetpack.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_rattletrap.vsndevts", context)
end

function aghanim_smith_jetpack:OnSpellStart()
    if not IsServer() then return end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_smith_jetpack", {duration = self:GetSpecialValueFor("duration")})

    local vDirection = self:GetCaster():GetForwardVector()
    vDirection.z = 0.0
    vDirection = vDirection:Normalized()
    local vTargetPos = self:GetCaster():GetAbsOrigin() + vDirection

    local kv =
    {
        duration = self:GetSpecialValueFor( "duration" ),
        vTargetX = vTargetPos.x,
        vTargetY = vTargetPos.y,
        vTargetZ = vTargetPos.z,
    }
    self:GetCaster():AddNewModifier( self:GetCaster(), self, "modifier_rattletrap_jetpack", kv )
end

modifier_aghanim_smith_jetpack = class({})

function modifier_aghanim_smith_jetpack:IsPurgable() return false end
function modifier_aghanim_smith_jetpack:IsHidden() return true end

function modifier_aghanim_smith_jetpack:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_MOVESPEED_MAX,
        MODIFIER_PROPERTY_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
    }

    return funcs
end

function modifier_aghanim_smith_jetpack:GetModifierMoveSpeed_Max( params )
    return 1000
end

function modifier_aghanim_smith_jetpack:GetModifierMoveSpeed_Limit( params )
    return 1000
end

function modifier_aghanim_smith_jetpack:GetModifierIgnoreMovespeedLimit( params )
    return 1
end

function modifier_aghanim_smith_jetpack:OnDestroy()
    if not IsServer() then return end

    local enemies = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), self:GetCaster(), self:GetAbility():GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, 0, 0, false )

    for _,enemy in pairs( enemies ) do
        local damage = self:GetAbility():GetSpecialValueFor("damage")
        ApplyDamage({attacker = self:GetCaster(), victim = enemy, ability = self, damage = damage, damage_type = DAMAGE_TYPE_MAGICAL})
    end
end
