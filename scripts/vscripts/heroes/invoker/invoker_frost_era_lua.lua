modifier_invoker_frost_era_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_frost_era_lua_cast_cd", "heroes/invoker/invoker_frost_era_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier( "modifier_invoker_frost_era_lua", "heroes/invoker/invoker_frost_era_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_invoker_frost_era_lua_slow", "heroes/invoker/invoker_frost_era_lua", LUA_MODIFIER_MOTION_NONE )

function invoker_invoke_lua:invoker_frost_era_lua()
    local kv = OrbController:GetAbilityKV("invoker_frost_era_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_frost_era_lua_cast_cd")
    if #custom_cd > 0 then
        kv.is_heal_disabled = 0
    end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_frost_era_lua", kv)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_frost_era_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_frost_era_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_frost_era_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_frost_era_lua_cast_cd")
    if #custom_cd > 0 then
        kv.is_heal_disabled = 0
    end
    self.remenant:AddNewModifier(self:GetCaster(), self, "modifier_invoker_frost_era_lua", kv)
end

modifier_invoker_frost_era_lua = class({})
--Classifications template
function modifier_invoker_frost_era_lua:GetTexture()
    return "invoker_frost_era_lua"
end

function modifier_invoker_frost_era_lua:IsHidden()
    return false
end

function modifier_invoker_frost_era_lua:IsDebuff()
    return false
end

function modifier_invoker_frost_era_lua:IsPurgable()
    return true
end

function modifier_invoker_frost_era_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_frost_era_lua:IsStunDebuff()
    return false
end

function modifier_invoker_frost_era_lua:RemoveOnDeath()
    return true
end

function modifier_invoker_frost_era_lua:DestroyOnExpire()
    return true
end

function modifier_invoker_frost_era_lua:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.slow = kv.slow
    self.radius = kv.radius
    self.is_heal_disabled = kv.is_heal_disabled
    self:SetDuration(kv.duration, true)
    self:StartIntervalThink(FrameTime())
    local pcf = ParticleManager:CreateParticle("particles/invoker_magicka/aoe_freeze/aoe_freeze_ground.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(pcf, 0, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(pcf, 1, Vector(self.radius, self.radius, self.radius))
    self:AddParticle(pcf, false, false, -1, false, false)
    EmitSoundOn("Hero_Lich.IceAge", self:GetCaster())
end

function modifier_invoker_frost_era_lua:OnIntervalThink()
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.radius,  DOTA_UNIT_TARGET_TEAM_ENEMY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _,unit in pairs(units) do
        unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_frost_era_lua_slow", {dur = 0.5, slow = self.slow, radius = self.radius, is_heal_disabled = self.is_heal_disabled})
    end
end

function modifier_invoker_frost_era_lua:GetStatusEffectName()
    return "particles/invoker_magicka/aoe_freeze/aoe_freeze_status_effect.vpcf"
end

function modifier_invoker_frost_era_lua:StatusEffectPriority()
    return 2
end

modifier_invoker_frost_era_lua_slow = class({})
--Classifications template
function modifier_invoker_frost_era_lua_slow:GetTexture()
    return "invoker_frost_era_lua"
end

function modifier_invoker_frost_era_lua_slow:IsHidden()
    return false
end

function modifier_invoker_frost_era_lua_slow:IsDebuff()
    return true
end

function modifier_invoker_frost_era_lua_slow:IsPurgable()
    return true
end

function modifier_invoker_frost_era_lua_slow:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_frost_era_lua_slow:IsStunDebuff()
    return false
end

function modifier_invoker_frost_era_lua_slow:RemoveOnDeath()
    return true
end

function modifier_invoker_frost_era_lua_slow:DestroyOnExpire()
    return true
end

function modifier_invoker_frost_era_lua_slow:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.is_heal_disabled = kv.is_heal_disabled
    self.slow = kv.slow * -1
    self:SetHasCustomTransmitterData( true )
    self:ForceRefresh()
    self:StartIntervalThink(0.5)
end

function modifier_invoker_frost_era_lua_slow:OnRefresh(kv)
    if not IsServer() then
        return
    end
    self:StartIntervalThink(0.5)
end

function modifier_invoker_frost_era_lua_slow:OnIntervalThink()
    self:Destroy()
end

function modifier_invoker_frost_era_lua_slow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_DISABLE_HEALING
    }
end

function modifier_invoker_frost_era_lua_slow:GetModifierMoveSpeedBonus_Percentage()
    return self.slow
end

function modifier_invoker_frost_era_lua_slow:GetDisableHealing()
    return self.is_heal_disabled
end

function modifier_invoker_frost_era_lua_slow:AddCustomTransmitterData()
    return {
        slow = self.slow,
    }
end

function modifier_invoker_frost_era_lua_slow:HandleCustomTransmitterData( data )
    self.slow = data.slow
end
