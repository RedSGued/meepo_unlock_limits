invoker_chaos_lua = class({})

LinkLuaModifier("modifier_invoker_chaos_lua", "heroes/invoker/invoker_chaos_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_chaos_lua:IsStealable()
    return false
end

function invoker_chaos_lua:Spawn()
    if not IsServer() then
        return
    end
    -- if GameRules:IsCheatMode() then
    self:SetLevel(1)
    -- end
end

function invoker_chaos_lua:ProcsMagicStick()
    return false
end

function invoker_chaos_lua:OnSpellStart()
    OrbController:AddOrb(self)
end

function invoker_chaos_lua:GetOrbModifier()
    return "modifier_invoker_chaos_lua"
end

modifier_invoker_chaos_lua = class({})
--Classifications template
function modifier_invoker_chaos_lua:GetParticleName()
    return "particles/invoker_magicka/chaos_sphere/chaos_sphere.vpcf"
end

function modifier_invoker_chaos_lua:IsHidden()
    return false
end

function modifier_invoker_chaos_lua:IsDebuff()
    return false
end

function modifier_invoker_chaos_lua:IsPurgable()
    return false
end

function modifier_invoker_chaos_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_chaos_lua:IsStunDebuff()
    return false
end

function modifier_invoker_chaos_lua:RemoveOnDeath()
    return false
end

function modifier_invoker_chaos_lua:DestroyOnExpire()
    return false
end

function modifier_invoker_chaos_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE + MODIFIER_ATTRIBUTE_PERMANENT
end

function modifier_invoker_chaos_lua:OnCreated()
    self.avoid_damage_chance = self:GetAbility():GetSpecialValueFor("avoid_damage_chance")
    if not IsServer() then
        return
    end
    local caster = self:GetParent()
    local pcf = ParticleManager:CreateParticle(self:GetParticleName(), PATTACH_OVERHEAD_FOLLOW, caster)
    ParticleManager:SetParticleControlEnt(pcf, 0, caster, PATTACH_POINT_FOLLOW, attach, caster:GetAbsOrigin(), false)
    ParticleManager:SetParticleControlEnt(pcf, 1, caster, PATTACH_POINT_FOLLOW, "attach_orb" .. (OrbController.orb_counter % 3 + 1), caster:GetAbsOrigin(), false)
    self.particle = pcf
end

function modifier_invoker_chaos_lua:OnDestroy()
    if not IsServer() then
        return
    end
    if self.particle then
        ParticleManager:DestroyParticle(self.particle, false)
        ParticleManager:ReleaseParticleIndex(self.particle)
    end
end

function modifier_invoker_chaos_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_AVOID_DAMAGE
    }
end

function modifier_invoker_chaos_lua:GetModifierAvoidDamage(data)
    if RollPercentage(self.avoid_damage_chance) then
        local backtrack_fx = ParticleManager:CreateParticle("particles/units/heroes/hero_faceless_void/faceless_void_backtrack.vpcf", PATTACH_POINT_FOLLOW, self:GetCaster())
		ParticleManager:SetParticleControl(backtrack_fx, 0, self:GetCaster():GetAbsOrigin())
		ParticleManager:ReleaseParticleIndex(backtrack_fx)
        return 1
    end
    return 0
end