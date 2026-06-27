invoker_nature_lua = class({})

LinkLuaModifier("modifier_invoker_nature_lua", "heroes/invoker/invoker_nature_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_nature_lua:IsStealable()
    return false
end

function invoker_nature_lua:Spawn()
    if not IsServer() then
        return
    end
    -- if GameRules:IsCheatMode() then
    self:SetLevel(1)
    -- end
end

function invoker_nature_lua:ProcsMagicStick()
    return false
end

function invoker_nature_lua:OnSpellStart()
    OrbController:AddOrb(self)
end

function invoker_nature_lua:GetOrbModifier()
    return "modifier_invoker_nature_lua"
end

modifier_invoker_nature_lua = class({})
--Classifications template
function modifier_invoker_nature_lua:GetParticleName()
    return "particles/invoker_magicka/stone_sphere/stone_sphere.vpcf"
end

function modifier_invoker_nature_lua:IsHidden()
    return false
end

function modifier_invoker_nature_lua:IsDebuff()
    return false
end

function modifier_invoker_nature_lua:IsPurgable()
    return false
end

function modifier_invoker_nature_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_nature_lua:IsStunDebuff()
    return false
end

function modifier_invoker_nature_lua:RemoveOnDeath()
    return false
end

function modifier_invoker_nature_lua:DestroyOnExpire()
    return false
end

function modifier_invoker_nature_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE + MODIFIER_ATTRIBUTE_PERMANENT
end

function modifier_invoker_nature_lua:OnCreated()
    self.damage_reduaction = self:GetAbility():GetSpecialValueFor("damage_reduaction")
    if not IsServer() then
        return
    end
    local caster = self:GetParent()
    local pcf = ParticleManager:CreateParticle(self:GetParticleName(), PATTACH_OVERHEAD_FOLLOW, caster)
    ParticleManager:SetParticleControlEnt(pcf, 0, caster, PATTACH_POINT_FOLLOW, attach, caster:GetAbsOrigin(), false)
    ParticleManager:SetParticleControlEnt(pcf, 1, caster, PATTACH_POINT_FOLLOW, "attach_orb" .. (OrbController.orb_counter % 3 + 1), caster:GetAbsOrigin(), false)
    self.particle = pcf
end

function modifier_invoker_nature_lua:OnDestroy()
    if not IsServer() then
        return
    end
    if self.particle then
        ParticleManager:DestroyParticle(self.particle, false)
        ParticleManager:ReleaseParticleIndex(self.particle)
    end
end

function modifier_invoker_nature_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
    }
end

function modifier_invoker_nature_lua:GetModifierIncomingDamage_Percentage()
    return -self.damage_reduaction
end