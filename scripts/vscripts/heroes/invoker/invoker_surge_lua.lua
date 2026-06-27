modifier_invoker_surge_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_surge_lua_cast_cd", "heroes/invoker/invoker_surge_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier( "modifier_invoker_surge_lua", "heroes/invoker/invoker_surge_lua", LUA_MODIFIER_MOTION_NONE )

function invoker_invoke_lua:invoker_surge_lua()
    local kv = OrbController:GetAbilityKV("invoker_surge_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_surge_lua_cast_cd")
    if #custom_cd > 0 then
        kv.duration = 0.3
    end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_surge_lua", kv)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_surge_lua_cast_cd", {duration = kv.AbilityCooldown})
end

modifier_invoker_surge_lua = class({})
--Classifications template
function modifier_invoker_surge_lua:GetTexture()
    return "invoker_surge_lua"
end

function modifier_invoker_surge_lua:IsHidden()
    return false
end

function modifier_invoker_surge_lua:IsDebuff()
    return false
end

function modifier_invoker_surge_lua:IsPurgable()
    return true
end

function modifier_invoker_surge_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_surge_lua:IsStunDebuff()
    return false
end

function modifier_invoker_surge_lua:RemoveOnDeath()
    return true
end

function modifier_invoker_surge_lua:DestroyOnExpire()
    return true
end

function modifier_invoker_surge_lua:OnCreated(kv)
    if not IsServer() then
        return
    end
	EmitSoundOn( "Hero_Dark_Seer.Surge", self:GetParent() )
end

function modifier_invoker_surge_lua:OnDestroy(kv)
    if not IsServer() then
        return
    end
	StopSoundOn( "Hero_Dark_Seer.Surge", self:GetParent() )
end

function modifier_invoker_surge_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE_MIN,
        MODIFIER_PROPERTY_STATUS_RESISTANCE
    }
end

function modifier_invoker_surge_lua:GetModifierMoveSpeed_AbsoluteMin()
    return 550
end

function modifier_invoker_surge_lua:GetModifierStatusResistance()
    return 30
end

function modifier_invoker_surge_lua:CheckState()
    return {
        [MODIFIER_STATE_UNSLOWABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

function modifier_invoker_surge_lua:GetEffectName()
	return "particles/invoker_magicka/surge/surge.vpcf"
end

function modifier_invoker_surge_lua:GetEffectAttachType()
	return PATTACH_POINT_FOLLOW
end