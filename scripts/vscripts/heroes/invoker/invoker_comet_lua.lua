modifier_invoker_comet_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_comet_lua_cast_cd", "heroes/invoker/invoker_comet_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier( "modifier_invoker_comet_lua", "heroes/invoker/invoker_comet_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_invoker_comet_lua_slow", "heroes/invoker/invoker_comet_lua", LUA_MODIFIER_MOTION_NONE )

function invoker_invoke_lua:invoker_comet_lua()
    local kv = OrbController:GetAbilityKV("invoker_comet_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_comet_lua_cast_cd")
    if #custom_cd > 0 then
        kv.projectile_range = 900
        kv.slow = 20
        kv.min_damage = 30
        kv.max_damage = 100
    end
    CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_comet_lua", kv, self:GetCaster():GetAbsOrigin(), self:GetCaster():GetTeamNumber(), false)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_comet_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_comet_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_comet_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_comet_lua_cast_cd")
    if #custom_cd > 0 then
        kv.projectile_range = 900
        kv.slow = 20
        kv.min_damage = 30
        kv.max_damage = 100
    end
    CreateModifierThinker(self.remenant, self, "modifier_invoker_comet_lua", kv, self.remenant:GetAbsOrigin(), self:GetCaster():GetTeamNumber(), false)
end

modifier_invoker_comet_lua = class({})
--Classifications template
function modifier_invoker_comet_lua:IsHidden()
    return true
end

function modifier_invoker_comet_lua:IsDebuff()
    return false
end

function modifier_invoker_comet_lua:IsPurgable()
    return false
end

function modifier_invoker_comet_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_comet_lua:IsStunDebuff()
    return false
end

function modifier_invoker_comet_lua:RemoveOnDeath()
    return false
end

function modifier_invoker_comet_lua:DestroyOnExpire()
    return true
end

function modifier_invoker_comet_lua:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.projectile_range = kv.projectile_range
    self.projectile_speed = kv.projectile_speed
    self.min_damage = kv.min_damage
    self.max_damage = kv.max_damage
    self.slow = kv.slow
    self.with = kv.with
    self.slow_duration = kv.slow_duration

    self.start_position = self:GetParent():GetAbsOrigin()
    self.hitted = {}
    self:SetDuration(self.projectile_range / self.projectile_speed , true)
    self.direction = (self:GetCaster():GetCursorPosition() - self:GetCaster():GetAbsOrigin()):Normalized()
    self.move_frame = self.projectile_speed * FrameTime()
    self:GetParent():SetAbsOrigin(self:GetParent():GetAbsOrigin() + self.direction * 125)
    -- EmitSoundOnLocationWithCaster(self:GetCaster():GetAbsOrigin(), "Hero_Invoker.DeafeningBlast", self:GetCaster())

    self.pcf = ParticleManager:CreateParticle("particles/invoker_magicka/stone_meteor/stone_meteor.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(self.pcf, 0, self:GetCaster():GetAbsOrigin())
    ParticleManager:SetParticleControl(self.pcf, 1, self.direction * self.projectile_speed)
    self:AddParticle(self.pcf, false, false, -1, false, false)
    EmitSoundOn("Hero_EarthSpirit.BoulderSmash.Target", self:GetParent())
    EmitSoundOn("Hero_EarthShaker.Whoosh", self:GetParent())
    self:StartIntervalThink(FrameTime())
end

function modifier_invoker_comet_lua:OnIntervalThink()
    AddFOWViewer(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), self.with, 0.1, true)
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.with, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, unit in pairs(units) do
        if not self.hitted[unit] then
            self.hitted[unit] = true
            -- EmitSoundOn("Hero_Invoker.DeafeningBlast.Target", unit)
            local delta_damage = (self.max_damage - self.min_damage) * math.min((self.start_position - self:GetParent():GetAbsOrigin()):Length2D() / (self.projectile_range / 2), 1)
            local damage = delta_damage + self.min_damage
            local dmg = ApplyDamage({ victim = unit, attacker = self:GetCaster(), damage = damage, damage_type = DAMAGE_TYPE_MAGICAL, ability = self:GetAbility()})
            unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_comet_lua_slow", { duration = self.slow_duration, slow = self.slow })
            if unit:IsRealHero() then
                self:Destroy()
                return
            end
        end
    end
    self:GetParent():SetAbsOrigin(self:GetParent():GetAbsOrigin() + self.direction * self.move_frame)
end

function modifier_invoker_comet_lua:OnDestroy()
    if not IsServer() then
        return
    end
    StopSoundOn("Hero_EarthShaker.Whoosh", self:GetParent())
    local pcf = ParticleManager:CreateParticle("particles/invoker_magicka/stone_meteor/stone_meteor_end_cap.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(pcf, 0, self:GetParent():GetAbsOrigin() + self.direction * self.move_frame * 3)
    ParticleManager:ReleaseParticleIndex(pcf)
    UTIL_Remove(self:GetParent())
end

modifier_invoker_comet_lua_slow = class({})
--Classifications template
function modifier_invoker_comet_lua_slow:GetTexture()
    return "invoker_comet_lua"
end

function modifier_invoker_comet_lua_slow:IsHidden()
    return false
end

function modifier_invoker_comet_lua_slow:IsDebuff()
    return true
end

function modifier_invoker_comet_lua_slow:IsPurgable()
    return true
end

function modifier_invoker_comet_lua_slow:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_comet_lua_slow:IsStunDebuff()
    return false
end

function modifier_invoker_comet_lua_slow:RemoveOnDeath()
    return true
end

function modifier_invoker_comet_lua_slow:DestroyOnExpire()
    return true
end

function modifier_invoker_comet_lua_slow:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.slow = kv.slow
    self:SetHasCustomTransmitterData( true )
    self:ForceRefresh()
end

function modifier_invoker_comet_lua_slow:AddCustomTransmitterData()
    return {
        slow = self.slow,
    }
end

function modifier_invoker_comet_lua_slow:HandleCustomTransmitterData( data )
    self.slow = data.slow
end

function modifier_invoker_comet_lua_slow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_invoker_comet_lua_slow:GetModifierMoveSpeedBonus_Percentage()
    return -self.slow
end