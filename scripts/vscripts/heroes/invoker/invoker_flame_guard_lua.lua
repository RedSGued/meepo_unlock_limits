modifier_invoker_flame_guard_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_flame_guard_lua_cast_cd", "heroes/invoker/invoker_flame_guard_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier( "modifier_invoker_flame_guard_lua", "heroes/invoker/invoker_flame_guard_lua", LUA_MODIFIER_MOTION_NONE )

function invoker_invoke_lua:invoker_flame_guard_lua()
    local kv = OrbController:GetAbilityKV("invoker_flame_guard_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_flame_guard_lua_cast_cd")
    if #custom_cd > 0 then
        kv.income_damage = -30
    end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_flame_guard_lua", kv)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_flame_guard_lua_cast_cd", {duration = kv.AbilityCooldown})
end

modifier_invoker_flame_guard_lua = class({})
--Classifications template
function modifier_invoker_flame_guard_lua:GetTexture()
    return "invoker_flame_guard_lua"
end

function modifier_invoker_flame_guard_lua:IsHidden()
    return false
end

function modifier_invoker_flame_guard_lua:IsDebuff()
    return false
end

function modifier_invoker_flame_guard_lua:IsPurgable()
    return false
end

function modifier_invoker_flame_guard_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_flame_guard_lua:IsStunDebuff()
    return false
end

function modifier_invoker_flame_guard_lua:RemoveOnDeath()
    return true
end

function modifier_invoker_flame_guard_lua:DestroyOnExpire()
    return true
end

function modifier_invoker_flame_guard_lua:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.income_damage = kv.income_damage
    self:SetDuration(kv.duration, true)
    local pcf = ParticleManager:CreateParticle("particles/invoker_magicka/invoker_lotus_shield/invoker_lotus_shield.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControlEnt(pcf, 0, self:GetCaster(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(pcf, 1, self:GetCaster(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
    self:AddParticle(pcf, false, false, -1, false, false)
    EmitSoundOn("Hero_Medusa.ManaShield.On", self:GetParent())
end

function modifier_invoker_flame_guard_lua:OnRefresh(kv)
    if not IsServer() then
        return
    end
    EmitSoundOn("Hero_Medusa.ManaShield.Off", self:GetParent())
    self.income_damage = kv.income_damage
    self:SetDuration(kv.duration, true)
end

function modifier_invoker_flame_guard_lua:CheckState()
    -- return {
    --     [MODIFIER_STATE_INVULNERABLE] = true,
    --     [MODIFIER_STATE_ATTACK_IMMUNE] = true,
    --     [MODIFIER_STATE_NO_HEALTH_BAR] = true,
    -- }
    return {
        [MODIFIER_STATE_INVULNERABLE] = self.income_damage == -200,
        [MODIFIER_STATE_ATTACK_IMMUNE] = self.income_damage == -200,
        [MODIFIER_STATE_NO_HEALTH_BAR] = self.income_damage == -200,
    }
end

function modifier_invoker_flame_guard_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
    }
end

function modifier_invoker_flame_guard_lua:GetModifierIncomingDamage_Percentage()
    return self.income_damage
end