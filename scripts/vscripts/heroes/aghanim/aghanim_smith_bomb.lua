
LinkLuaModifier("modifier_aghanim_smith_bomb_debuff", "heroes/aghanim/aghanim_smith_bomb", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_smith_bomb_silenced", "heroes/aghanim/aghanim_smith_bomb", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_smith_bomb_cast", "heroes/aghanim/aghanim_smith_bomb", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_aghanim_smith_bomb_thinker", "heroes/aghanim/aghanim_smith_bomb", LUA_MODIFIER_MOTION_NONE )

aghanim_smith_bomb = class({})

function aghanim_smith_bomb:Precache(context)
    PrecacheResource("particle", "particles/generic_gameplay/generic_silenced.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_techies/techies_land_mine_explode.vpcf", context)
    PrecacheResource("model", "models/heroes/techies/fx_techies_remotebomb_underhollow.vmdl", context)
    PrecacheResource("soundfile", "soundevents/custom_sounds.vsndevts", context)
end

function aghanim_smith_bomb:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function aghanim_smith_bomb:OnSpellStart()
    if not IsServer() then return end
    if self:GetCaster():HasScepter() then
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_invul_scepter", {duration = 2})
    end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_smith_bomb_cast", {duration = 2})
    self.point = self:GetCursorPosition()
end

modifier_aghanim_smith_bomb_cast = class({})
function modifier_aghanim_smith_bomb_cast:IsHidden() return false end
function modifier_aghanim_smith_bomb_cast:IsPurgable() return false end
function modifier_aghanim_smith_bomb_cast:IsPurgeException() return false end

function modifier_aghanim_smith_bomb_cast:OnCreated()
    if not IsServer() then return end
    --self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_6)
end

function modifier_aghanim_smith_bomb_cast:CheckState()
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

function modifier_aghanim_smith_bomb_cast:OnDestroy()
    if not IsServer() then return end

    self:GetCaster():FadeGesture(ACT_DOTA_CAST_ABILITY_6)

    self:GetAbility():SetActivated(false)

    local point = self:GetAbility().point

    self:GetCaster():EmitSound("Birzha.BombStart")

    local spawn_point = self:GetCaster():GetAttachmentOrigin(self:GetCaster():ScriptLookupAttachment("attach_staff_fx"))
    spawn_point.z = self:GetCaster():GetAbsOrigin().z
    local dummy = CreateUnitByName( "npc_dota_companion", spawn_point, false, nil, nil, self:GetCaster():GetTeamNumber() )
    dummy:SetAbsOrigin(spawn_point)
    dummy:SetModel("models/heroes/techies/fx_techies_remotebomb_underhollow.vmdl")
    dummy:SetOriginalModel("models/heroes/techies/fx_techies_remotebomb_underhollow.vmdl")
    dummy:SetModelScale(1)

    local distance_teleport = (point - spawn_point):Length2D()
    local direciton = (point - self:GetCaster():GetAbsOrigin())
    direciton.z = 0
    direciton = direciton:Normalized()

    local knockback = dummy:AddNewModifier(
        self:GetCaster(),
        self:GetAbility(),
        "modifier_generic_knockback_lua_aghanim",
        {
            direction_x = direciton.x,
            direction_y = direciton.y,
            distance = distance_teleport,
            height = 250,
            duration = self:GetAbility():GetSpecialValueFor("fly_duration"),
        }
    )

    local last_damage = self:GetAbility():GetSpecialValueFor("damage") + (self:GetCaster():GetMaxMana() / 100 * self:GetAbility():GetSpecialValueFor("mana_damage"))
    local silence_duration = self:GetAbility():GetSpecialValueFor("silence_duration")
    local slow_cd = self:GetAbility():GetSpecialValueFor("slow_cd")
    local radius = self:GetAbility():GetSpecialValueFor("radius")
    local ab = self:GetAbility()

    local callback = function( bInterrupted )
        local enemies = FindUnitsInRadius( ab:GetCaster():GetTeamNumber(), dummy:GetAbsOrigin(), ab:GetCaster(), radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, 0, 0, false )
        for _,enemy in pairs( enemies ) do
            enemy:AddNewModifier(ab:GetCaster(), ab, "modifier_aghanim_smith_bomb_silenced", {duration = silence_duration})
            enemy:AddNewModifier(ab:GetCaster(), ab, "modifier_aghanim_smith_bomb_debuff", {duration = slow_cd})
            ApplyDamage({attacker = ab:GetCaster(), victim = enemy, ability = ab, damage = last_damage, damage_type = DAMAGE_TYPE_PHYSICAL})
        end

        local creeps = FindUnitsInRadius( ab:GetCaster():GetTeamNumber(), dummy:GetAbsOrigin(), ab:GetCaster(), radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC, 0, 0, false )
        for _,creep in pairs( creeps ) do
            creep:AddNewModifier(ab:GetCaster(), ab, "modifier_aghanim_smith_bomb_silenced", {duration = silence_duration})
            creep:AddNewModifier(ab:GetCaster(), ab, "modifier_aghanim_smith_bomb_debuff", {duration = slow_cd})
            ApplyDamage({attacker = ab:GetCaster(), victim = creep, ability = ab, damage = last_damage, damage_type = DAMAGE_TYPE_PHYSICAL})
        end

        local particle_explosion_fx = ParticleManager:CreateParticle("particles/units/heroes/hero_techies/techies_land_mine_explode.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(particle_explosion_fx, 0, dummy:GetAbsOrigin())
        ParticleManager:SetParticleControl(particle_explosion_fx, 1, dummy:GetAbsOrigin())
        ParticleManager:SetParticleControl(particle_explosion_fx, 2, Vector(radius, 1, 1))
        ParticleManager:ReleaseParticleIndex(particle_explosion_fx)

        EmitSoundOnLocationWithCaster(dummy:GetAbsOrigin(), "Birzha.MineBomb", ab:GetCaster())

        UTIL_Remove(dummy)

        ab:SetActivated(true)

        local modifier_aghanim_change_style_main_smith = ab:GetCaster():FindModifierByName("modifier_aghanim_change_style_main_smith")
        if modifier_aghanim_change_style_main_smith then
            modifier_aghanim_change_style_main_smith.cooldown = #enemies
        end

        ab:GetCaster():AddNewModifier(ab:GetCaster(), nil, "modifier_remove_aghanim_styles_add", {duration = 0.5})
    end

    knockback:SetEndCallback( callback )

    dummy:AddNewModifier(dummy, self:GetAbility(), "modifier_aghanim_smith_bomb_thinker", {})
end

modifier_aghanim_smith_bomb_debuff = class({})

function modifier_aghanim_smith_bomb_debuff:GetTexture() return "aghanim_bomb" end

function modifier_aghanim_smith_bomb_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_aghanim_smith_bomb_debuff:GetModifierMoveSpeedBonus_Percentage()
    return -30
end

modifier_aghanim_smith_bomb_silenced = class({})

function modifier_aghanim_smith_bomb_silenced:GetTexture() return "aghanim_bomb" end

function modifier_aghanim_smith_bomb_silenced:GetEffectName()
    return "particles/generic_gameplay/generic_silenced.vpcf"
end

function modifier_aghanim_smith_bomb_silenced:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW 
end

function modifier_aghanim_smith_bomb_silenced:CheckState()
    return 
    {
        [MODIFIER_STATE_SILENCED] = true
    }
end

modifier_aghanim_smith_bomb_thinker = class({})
function modifier_aghanim_smith_bomb_thinker:IsHidden() return true end
function modifier_aghanim_smith_bomb_thinker:IsPurgable() return false end
function modifier_aghanim_smith_bomb_thinker:IsPurgeException() return false end
function modifier_aghanim_smith_bomb_thinker:CheckState()
    return
    {
        [MODIFIER_STATE_OUT_OF_GAME] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end