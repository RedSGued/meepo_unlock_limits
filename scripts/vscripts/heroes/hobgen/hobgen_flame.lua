hobgen_flame = class({})

LinkLuaModifier("modifier_hobgen_flame", "heroes/hobgen/hobgen_flame", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_hobgen_flame_to_proc", "heroes/hobgen/hobgen_flame", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_hobgen_flame_debuff", "heroes/hobgen/hobgen_flame", LUA_MODIFIER_MOTION_NONE)

function hobgen_flame:Precache(context)
    PrecacheResource( "particle", 'particles/underlords/hobgen/hobgen_molten_armor.vpcf', context )
end

function hobgen_flame:Spawn()
    if not IsServer() then
        return
    end
    self:SetLevel(1)
end

function hobgen_flame:GetIntrinsicModifierName()
    return "modifier_hobgen_flame"
end

modifier_hobgen_flame = class({})
--Classifications template

function modifier_hobgen_flame:IsHidden()
    return true
end

function modifier_hobgen_flame:IsDebuff()
    return false
end

function modifier_hobgen_flame:IsPurgable()
    return false
end

function modifier_hobgen_flame:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_hobgen_flame:IsStunDebuff()
    return false
end

function modifier_hobgen_flame:RemoveOnDeath()
    return false
end

function modifier_hobgen_flame:DestroyOnExpire()
    return false
end

function modifier_hobgen_flame:OnCreated()
    self.duration = self:GetAbility():GetSpecialValueFor("duration")
end

function modifier_hobgen_flame:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_hobgen_flame:OnAttackLanded(data)
    if data.attacker == self:GetParent() and not data.attacker:IsIllusion() then
        -- if data.attacker:HasModifier("") then
            data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_hobgen_flame_debuff", {duration = self.duration * (1 - data.target:GetStatusResistance())})
            -- local mod = data.target:FindModifierByName("modifier_hobgen_flame_to_proc")
            -- if mod then
            --     mod:Destroy()
            -- end
            -- return
        -- end
        -- local mod = data.target:FindModifierByName("modifier_hobgen_flame_to_proc")
        -- if mod then
        --     mod:Destroy()
        --     data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_hobgen_flame_debuff", {duration = self.duration})
        -- else
        --     data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_hobgen_flame_to_proc", {duration = 10})
        -- end
    end
end

modifier_hobgen_flame_debuff = class({})
--Classifications template
function modifier_hobgen_flame_debuff:GetTexture()
    return "hobgen_kaboom_psd"
end

function modifier_hobgen_flame_debuff:IsHidden()
    return false
end

function modifier_hobgen_flame_debuff:IsDebuff()
    return true
end

function modifier_hobgen_flame_debuff:IsPurgable()
    return true
end

function modifier_hobgen_flame_debuff:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_hobgen_flame_debuff:IsStunDebuff()
    return false
end

function modifier_hobgen_flame_debuff:RemoveOnDeath()
    return true
end

function modifier_hobgen_flame_debuff:DestroyOnExpire()
    return true
end

function modifier_hobgen_flame_debuff:OnCreated()
    if not IsServer() then
        return
    end
    local mod = self:GetCaster():FindModifierByName("modifier_hobgen_flame_armor")
    if mod then
        -- mod:IncrementStackCount()
        mod.burned_targets[self:GetParent()] = true
    end
    self:StartIntervalThink(1)
    -- local pcf = ParticleManager:CreateParticle("particles/underlords/hobgen/hobgen_molten_armor.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    -- self:AddParticle(pcf, false, false, -1, false, false)
end

function modifier_hobgen_flame_debuff:OnDestroy()
    if not IsServer() then
        return
    end
    local mod = self:GetCaster():FindModifierByName("modifier_hobgen_flame_armor")
    if mod then
        mod.burned_targets[self:GetParent()] = nil
        -- mod:DecrementStackCount()
    end
end

function modifier_hobgen_flame_debuff:OnIntervalThink()
    if self:GetParent():FindModifierByName("modifier_hobgen_friendly_fire_slow") or self:GetParent():FindModifierByName("modifier_hobgen_flame_armor_fire") then
        return
    end
    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = self:GetParent():GetHealth() * self:GetAbility():GetSpecialValueFor("damage_fire") / 100,
        damage_type = DAMAGE_TYPE_MAGICAL,
        damage_flags = 0,
        ability = self:GetAbility()
    })
end

function modifier_hobgen_flame_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOOLTIP
    }
end

function modifier_hobgen_flame_debuff:OnTooltip()
    return self:GetAbility():GetSpecialValueFor("damage_fire")
end

function modifier_hobgen_flame_debuff:GetEffectName()
    return "particles/underlords/hobgen/hobgen_airstrike_debuff.vpcf"
end

function modifier_hobgen_flame_debuff:GetEffectAttachType()
    return PATTACH_POINT_FOLLOW
end

modifier_hobgen_flame_to_proc = class({})
--Classifications template
function modifier_hobgen_flame_to_proc:GetTexture()
    return "hobgen_melting_point_psd"
end

function modifier_hobgen_flame_to_proc:IsHidden()
    return false
end

function modifier_hobgen_flame_to_proc:IsDebuff()
    return true
end

function modifier_hobgen_flame_to_proc:IsPurgable()
    return false
end

function modifier_hobgen_flame_to_proc:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_hobgen_flame_to_proc:IsStunDebuff()
    return false
end

function modifier_hobgen_flame_to_proc:RemoveOnDeath()
    return true
end

function modifier_hobgen_flame_to_proc:DestroyOnExpire()
    return true
end
