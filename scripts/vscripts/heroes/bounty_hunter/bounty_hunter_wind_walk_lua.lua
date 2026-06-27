LinkLuaModifier( "modifier_bounty_hunter_wind_walk_lua", "heroes/bounty_hunter/bounty_hunter_wind_walk_lua", LUA_MODIFIER_MOTION_NONE )

bounty_hunter_wind_walk_lua = class({})

function bounty_hunter_wind_walk_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "bounty_hunter_wind_walk_30lvl"
    end
    return "bounty_hunter_wind_walk"
end

function bounty_hunter_wind_walk_lua:OnSpellStart()
    if not IsServer() then return end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_bounty_hunter_wind_walk_lua", {duration = self:GetSpecialValueFor("duration")})
    EmitSoundOn("Hero_BountyHunter.WindWalk", self:GetCaster())
end

modifier_bounty_hunter_wind_walk_lua = class({})
function modifier_bounty_hunter_wind_walk_lua:IsHidden() return false end
function modifier_bounty_hunter_wind_walk_lua:IsDebuff() return false end
function modifier_bounty_hunter_wind_walk_lua:IsPurgable() return false end
function modifier_bounty_hunter_wind_walk_lua:IsPurgeException() return false end
function modifier_bounty_hunter_wind_walk_lua:IsStunDebuff() return false end
function modifier_bounty_hunter_wind_walk_lua:RemoveOnDeath() return true end
function modifier_bounty_hunter_wind_walk_lua:DestroyOnExpire() return true end
function modifier_bounty_hunter_wind_walk_lua:OnCreated()
    self.fade_time = self:GetAbility():GetSpecialValueFor("fade_time")
    self.stun_duration = self:GetAbility():GetSpecialValueFor("stun_duration")
    self.damage_reduction_pct = self:GetAbility():GetSpecialValueFor("damage_reduction_pct") * (-1)
    self.duration = self:GetDuration()
    self.exceptions_ability = 
    {
        ["bounty_hunter_wind_walk_lua"] = true,
        ["bounty_hunter_track_lua"] = true
    }
    if not IsServer() then return end
    local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_bounty_hunter/bounty_hunter_windwalk.vpcf", PATTACH_ABSORIGIN, self:GetParent())
    ParticleManager:SetParticleControlEnt(pcf, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(pcf)

    self:StartIntervalThink(FrameTime())
end

function modifier_bounty_hunter_wind_walk_lua:OnRefresh()
    self.fade_time = self:GetAbility():GetSpecialValueFor("fade_time")
    self.stun_duration = self:GetAbility():GetSpecialValueFor("stun_duration")
    self.damage_reduction_pct = self:GetAbility():GetSpecialValueFor("damage_reduction_pct") * (-1)
    self.duration = self:GetDuration()
    if not IsServer() then return end
    local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_bounty_hunter/bounty_hunter_windwalk.vpcf", PATTACH_ABSORIGIN, self:GetParent())
    ParticleManager:SetParticleControlEnt(pcf, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(pcf)

    local pcf = ParticleManager:CreateParticle("particles/generic_hero_status/status_invisibility_start.vpcf", PATTACH_ABSORIGIN, self:GetParent())
    ParticleManager:SetParticleControlEnt(pcf, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(pcf)
end

function modifier_bounty_hunter_wind_walk_lua:OnIntervalThink()
    if not IsServer() then return end
    local effect_multiple = math.min((self:GetDuration() - self:GetRemainingTime()), 1)
    if effect_multiple < 1 then return end
    if self:GetAbility():bIsUpgraded() then
        if not self:GetParent():HasModifier("modifier_invisible_truesight_immune") then
            self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_invisible_truesight_immune", {})
        end
    end
end

function modifier_bounty_hunter_wind_walk_lua:OnDestroy()
    if not IsServer() then
        return
    end
    self:GetParent():RemoveModifierByName("modifier_invisible_truesight_immune")
end

function modifier_bounty_hunter_wind_walk_lua:DeclareFunctions()
    return 
    {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_PROPERTY_INVISIBILITY_LEVEL,
        MODIFIER_PROPERTY_PERSISTENT_INVISIBILITY
    }
end

function modifier_bounty_hunter_wind_walk_lua:CustomOnAttackLanded(params)
    if params.attacker ~= self:GetParent() then return end
    if params.target == self:GetParent() then return end
    local effect_multiple = math.min((self:GetDuration() - self:GetRemainingTime()), 1)
    -- if effect_multiple < self.fade_time then return end
    if not params.target:IsBuilding() then
        params.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_stunned", {duration = self.stun_duration * (1-params.target:GetStatusResistance())})
    end
    self:Destroy()
end

function modifier_bounty_hunter_wind_walk_lua:CustomOnAbilityFullyCast(params)
    if params.unit ~= self:GetParent() then return end
    if params.ability == nil then return end
    if self.exceptions_ability[params.ability:GetAbilityName()] then return end
    local effect_multiple = math.min((self:GetDuration() - self:GetRemainingTime()), 1)
    if effect_multiple < self.fade_time then return end
    self:Destroy()
end

function modifier_bounty_hunter_wind_walk_lua:GetModifierIncomingDamage_Percentage()
    local effect_multiple = math.min((self:GetDuration() - self:GetRemainingTime()), 1)
    if effect_multiple < self.fade_time then return end
    return self.damage_reduction_pct
end

function modifier_bounty_hunter_wind_walk_lua:GetModifierPersistentInvisibility()
    return self:GetAbility():bIsUpgraded() and 1 or 0
end

function modifier_bounty_hunter_wind_walk_lua:CheckState()
    local effect_multiple = math.min((self:GetDuration() - self:GetRemainingTime()), 1)
    if effect_multiple < self.fade_time then return end
    return 
    {
        [MODIFIER_STATE_INVISIBLE] = true,
		[MODIFIER_STATE_NOT_ON_MINIMAP_FOR_ENEMIES] = true,
        [MODIFIER_STATE_TRUESIGHT_IMMUNE] = self:GetAbility():bIsUpgraded() and 1 or 0
    }
end

function modifier_bounty_hunter_wind_walk_lua:GetModifierInvisibilityLevel()
    local effect_multiple = math.min((self:GetDuration() - self:GetRemainingTime()) / self.fade_time, 1)
    return 1 * effect_multiple
end
