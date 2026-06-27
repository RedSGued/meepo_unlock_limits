modifier_invoker_nature_shield_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_nature_shield_lua_cast_cd", "heroes/invoker/invoker_nature_shield_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier( "modifier_invoker_nature_shield_lua", "heroes/invoker/invoker_nature_shield_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_invoker_nature_shield_lua_slow", "heroes/invoker/invoker_nature_shield_lua", LUA_MODIFIER_MOTION_NONE )

function invoker_invoke_lua:invoker_nature_shield_lua()
    local kv = OrbController:GetAbilityKV("invoker_nature_shield_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_nature_shield_lua_cast_cd")
    if #custom_cd > 0 then
        kv.heal = 1
    end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_nature_shield_lua", kv)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_nature_shield_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_nature_shield_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_nature_shield_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_nature_shield_lua_cast_cd")
    if #custom_cd > 0 then
        kv.heal = 1
    end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_nature_shield_lua", kv)
end

modifier_invoker_nature_shield_lua = class({})
--Classifications template
function modifier_invoker_nature_shield_lua:GetTexture()
    return "nature_shield_lua"
end

function modifier_invoker_nature_shield_lua:IsHidden()
    return false
end

function modifier_invoker_nature_shield_lua:IsDebuff()
    return false
end

function modifier_invoker_nature_shield_lua:IsPurgable()
    return true
end

function modifier_invoker_nature_shield_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_nature_shield_lua:IsStunDebuff()
    return false
end

function modifier_invoker_nature_shield_lua:RemoveOnDeath()
    return true
end

function modifier_invoker_nature_shield_lua:DestroyOnExpire()
    return true
end

function modifier_invoker_nature_shield_lua:OnCreated(kv)
    if not IsServer() then
        return
    end
    self:SetDuration(kv.duration, true)
    self.as_slow = kv.as_slow
    self.as_slow_duration = kv.as_slow_duration
    self.shield_max = kv.shield_hp / 100 * self:GetParent():GetMaxHealth()
    self.shield_current = kv.shield_hp / 100 * self:GetParent():GetMaxHealth()
    self.regeneration = kv.regeneration
    local pcf = ParticleManager:CreateParticle("particles/invoker_magicka/invoker_live_shield/live_shield.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    self:AddParticle(pcf, false, false, -1, false, false)
    EmitSoundOn("Hero_OgreMagi.FireShield.Target", self:GetParent())
    self:SetHasCustomTransmitterData( true )
end

function modifier_invoker_nature_shield_lua:OnRefresh(kv)
    if not IsServer() then
        return
    end
    self.shield_max = kv.shield_hp / 100 * self:GetParent():GetMaxHealth() + self.shield_max
    self.shield_current = kv.shield_hp / 100 * self:GetParent():GetMaxHealth() + self.shield_current
    self.regeneration = kv.regeneration
end

function modifier_invoker_nature_shield_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT,

        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_invoker_nature_shield_lua:GetModifierConstantHealthRegen()
    return self.regeneration
end

function modifier_invoker_nature_shield_lua:GetModifierIncomingDamageConstant(data)
    if IsClient() then
        if data.report_max then
            return self.shield_max
        else
            return self.shield_current
        end
    end
    local remain = self.shield_current - data.damage
    if remain > 0 then
        self.shield_current = self.shield_current - data.damage
        self:SendBuffRefreshToClients()
        return -data.damage
    else
        self.shield_current = 0
        self:Destroy()
        return -self.shield_current
    end
end

function modifier_invoker_nature_shield_lua:CustomOnAttackLanded(data)
    if data.target == self:GetParent() and not data.target:IsBuilding() then
        data.attacker:AddNewModifier(data.attacker, self:GetAbility(), "modifier_invoker_nature_shield_lua_slow", {duration = self.as_slow_duration, as_slow = self.as_slow})
    end
end

function modifier_invoker_nature_shield_lua:AddCustomTransmitterData()
    return {
        shield_max = self.shield_max,
        shield_current = self.shield_current,
        regeneration = self.regeneration,
    }
end

function modifier_invoker_nature_shield_lua:HandleCustomTransmitterData( data )
    self.shield_max = data.shield_max
    self.shield_current = data.shield_current
    self.regeneration = data.regeneration
end

function modifier_invoker_nature_shield_lua:GetStatusEffectName()
    return "particles/invoker_magicka/invoker_live_shield/status_effect_live_shield.vpcf"
end

function modifier_invoker_nature_shield_lua:StatusEffectPriority()
    return 10
end

modifier_invoker_nature_shield_lua_slow = class({})
--Classifications template
function modifier_invoker_nature_shield_lua_slow:GetTexture()
    return "nature_shield_lua"
end

function modifier_invoker_nature_shield_lua_slow:IsHidden()
    return false
end

function modifier_invoker_nature_shield_lua_slow:IsDebuff()
    return true
end

function modifier_invoker_nature_shield_lua_slow:IsPurgable()
    return true
end

function modifier_invoker_nature_shield_lua_slow:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_nature_shield_lua_slow:IsStunDebuff()
    return false
end

function modifier_invoker_nature_shield_lua_slow:RemoveOnDeath()
    return true
end

function modifier_invoker_nature_shield_lua_slow:DestroyOnExpire()
    return true
end

function modifier_invoker_nature_shield_lua_slow:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.as_slow = kv.as_slow
    local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_lich/lich_ice_spire_debuff.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    self:AddParticle(pcf, false, false, -1, false, false)
    self:SetHasCustomTransmitterData( true )
    self:ForceRefresh()
end

function modifier_invoker_nature_shield_lua_slow:AddCustomTransmitterData()
    return {
        as_slow = self.as_slow,
    }
end

function modifier_invoker_nature_shield_lua_slow:HandleCustomTransmitterData( data )
    self.as_slow = data.as_slow
end

function modifier_invoker_nature_shield_lua_slow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
    }
end

function modifier_invoker_nature_shield_lua_slow:GetModifierAttackSpeedBonus_Constant()
    return -self.as_slow
end