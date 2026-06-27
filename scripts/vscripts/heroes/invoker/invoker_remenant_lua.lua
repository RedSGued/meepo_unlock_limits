modifier_invoker_remenant_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_remenant_lua_cast_cd", "heroes/invoker/invoker_remenant_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_invoker_remenant_lua", "heroes/invoker/invoker_remenant_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_remenant_lua_hidden", "heroes/invoker/invoker_remenant_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_remenant_lua()
    local kv = OrbController:GetAbilityKV("invoker_remenant_lua")
	local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_remenant_lua_cast_cd")
    if #custom_cd > 0 then
        kv.outgoing_damage = -200
    end
    if self.remenant and not self.remenant:IsNull() then
        local modifier = self.remenant:FindModifierByName("modifier_invoker_remenant_lua")
        if modifier then
            modifier:Destroy()
        end
    end
    self.remenant:SetAbsOrigin(self:GetCursorPosition())
    local mod = self.remenant:FindModifierByName("modifier_invulnerable")
    if mod then
        mod:Destroy()
    end
    self.remenant:AddNewModifier(self:GetCaster(), self, "modifier_invoker_remenant_lua", kv)
    EmitSoundOn("Hero_EmberSpirit.FireRemnant.Create", self.remenant)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_remenant_lua_cast_cd", {duration = kv.AbilityCooldown})
end

modifier_invoker_remenant_lua = class({})
--Classifications template
function modifier_invoker_remenant_lua:IsHidden()
    return true
end

function modifier_invoker_remenant_lua:IsDebuff()
    return false
end

function modifier_invoker_remenant_lua:IsPurgable()
    return false
end

function modifier_invoker_remenant_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_remenant_lua:IsStunDebuff()
    return false
end

function modifier_invoker_remenant_lua:RemoveOnDeath()
    return true
end

function modifier_invoker_remenant_lua:DestroyOnExpire()
    return true
end

function modifier_invoker_remenant_lua:OnCreated(kv)
    if not IsServer() then
        return
    end
    local mod = self:GetParent():FindModifierByName("modifier_invoker_remenant_lua_hidden")
    if mod then
        mod:Destroy()
    end
    self:SetDuration(kv.duration, true)
    self.outgoing_damage = kv.outgoing_damage
    -- local iParticleID = ParticleManager:CreateParticle("particles/invoker_magicka/invoker_remnant_dash/remnant_dash.vpcf", PATTACH_CUSTOMORIGIN, self:GetParent())
    -- self:AddParticle(iParticleID, true, false, -1, false, false)
end

function modifier_invoker_remenant_lua:OnDestroy()
    if not IsServer() then
        return
    end
    EmitSoundOnLocationWithCaster( _G.remenant:GetAbsOrigin(), "Hero_EmberSpirit.FireRemnant.Explode", self:GetCaster())
    -- self:GetAbility().remenant = nil
    -- _G.remenant = nil
    _G.OrbController.orbs_remenant = {}
    self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_remenant_lua_hidden", {})
end

function modifier_invoker_remenant_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION_WEIGHT
    }
end

function modifier_invoker_remenant_lua:GetModifierTotalDamageOutgoing_Percentage()
    return self.outgoing_damage
end

function modifier_invoker_remenant_lua:GetOverrideAnimation()
    return ACT_DOTA_CONSTANT_LAYER
end

function modifier_invoker_remenant_lua:GetOverrideAnimationWeight()
    return 1
end

function modifier_invoker_remenant_lua:GetStatusEffectName()
    return "particles/invoker_magicka/invoker_tempest_double/status_effect_invoker_tempest.vpcf"
end

function modifier_invoker_remenant_lua:StatusEffectPriority()
    return 10
end

function modifier_invoker_remenant_lua:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_DISARMED] = true
    }
end

modifier_invoker_remenant_lua_hidden = class({})
--Classifications template
function modifier_invoker_remenant_lua_hidden:IsHidden()
    return true
end

function modifier_invoker_remenant_lua_hidden:IsDebuff()
    return false
end

function modifier_invoker_remenant_lua_hidden:IsPurgable()
    return false
end

function modifier_invoker_remenant_lua_hidden:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_remenant_lua_hidden:IsStunDebuff()
    return false
end

function modifier_invoker_remenant_lua_hidden:RemoveOnDeath()
    return false
end

function modifier_invoker_remenant_lua_hidden:DestroyOnExpire()
    return false
end

function modifier_invoker_remenant_lua_hidden:OnCreated()
    if not IsServer() then
        return
    end
    self:GetParent():AddNoDraw()
    self:GetParent():SetDayTimeVisionRange(0)
    self:GetParent():SetNightTimeVisionRange(0)
end

function modifier_invoker_remenant_lua_hidden:OnDestroy()
    if not IsServer() then
        return
    end
    self:GetParent():RemoveNoDraw()
    self:GetParent():SetDayTimeVisionRange(600)
    self:GetParent():SetNightTimeVisionRange(600)
end

function modifier_invoker_remenant_lua_hidden:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_ATTACK_IMMUNE] = true,
        [MODIFIER_STATE_MAGIC_IMMUNE] = true,
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_MUTED] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_OUT_OF_GAME] = true,
        [MODIFIER_STATE_MUTED] = true,
    }
end
