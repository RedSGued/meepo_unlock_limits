invoker_exort_lua = class({})

LinkLuaModifier("modifier_invoker_exort_lua", "heroes/invoker/invoker_exort_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_exort_lua:IsStealable()
    return false
end

function invoker_exort_lua:Spawn()
    if not IsServer() then
        return
    end
    Timers:CreateTimer(FrameTime(),function()
        self.main_ability = self:GetCaster():AddAbility("invoker_exort")
        self.main_ability:SetHidden(true)
    end)
end

function invoker_exort_lua:ProcsMagicStick()
    return false
end

function invoker_exort_lua:OnInventoryContentsChanged()
    if self:GetCaster():HasScepter() and not self.secepter_applied then
        if self:GetCaster():GetHeroFacetID() == 5 then
            self:SetLevel(self:GetLevel() + 2)
        else
            self:SetLevel(self:GetLevel() + 1)
        end
        self.secepter_applied = true
    elseif not self:GetCaster():HasScepter() and self.secepter_applied then
        if self:GetCaster():GetHeroFacetID() == 5 then
            self:SetLevel(self:GetLevel() - 2)
        else
            self:SetLevel(self:GetLevel() - 1)
        end
        self.secepter_applied = false
    end
end

function invoker_exort_lua:OnUpgrade()
    if not ABILITIES_SPECIAL_UPGRADE_FLAGS.invoker_flag then
        self.main_ability:SetLevel(self:GetLevel())
        return
    end
    self:GetCaster():ModifyIntellect(1)
end

function invoker_exort_lua:OnHeroLevelUp()
    if self:GetSpecialValueFor("upgrade_at_level") == self:GetCaster():GetLevel() and self:GetCaster():GetHeroFacetID() == 5 then
        self:SetLevel(self:GetLevel() + 1)
    end
end

function invoker_exort_lua:OnSpellStart()
    if not ABILITIES_SPECIAL_UPGRADE_FLAGS.invoker_flag then
        self.main_ability:OnSpellStart()
        return
    end
    OrbController:AddOrb(self)
end

function invoker_exort_lua:GetOrbModifier()
    return "modifier_invoker_exort_lua"
end

modifier_invoker_exort_lua = class({})
--Classifications template
function modifier_invoker_exort_lua:GetParticleName()
    return "particles/units/heroes/hero_invoker/invoker_exort_orb.vpcf"
end

function modifier_invoker_exort_lua:IsHidden()
    return false
end

function modifier_invoker_exort_lua:IsDebuff()
    return false
end

function modifier_invoker_exort_lua:IsPurgable()
    return false
end

function modifier_invoker_exort_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_exort_lua:IsStunDebuff()
    return false
end

function modifier_invoker_exort_lua:RemoveOnDeath()
    return false
end

function modifier_invoker_exort_lua:DestroyOnExpire()
    return false
end

function modifier_invoker_exort_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE + MODIFIER_ATTRIBUTE_PERMANENT
end

function modifier_invoker_exort_lua:OnCreated()
    if not IsServer() then
        return
    end
    local caster = self:GetParent()
    local pcf = ParticleManager:CreateParticle(self:GetParticleName(), PATTACH_OVERHEAD_FOLLOW, caster)
    ParticleManager:SetParticleControlEnt(pcf, 0, caster, PATTACH_POINT_FOLLOW, attach, caster:GetAbsOrigin(), false)
    ParticleManager:SetParticleControlEnt(pcf, 1, caster, PATTACH_POINT_FOLLOW, "attach_orb" .. (OrbController.orb_counter % 3 + 1), caster:GetAbsOrigin(), false)
    self.particle = pcf
end

function modifier_invoker_exort_lua:OnDestroy()
    if not IsServer() then
        return
    end
    if self.particle then
        ParticleManager:DestroyParticle(self.particle, false)
        ParticleManager:ReleaseParticleIndex(self.particle)
    end
end

function modifier_invoker_exort_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE
    }
end

function modifier_invoker_exort_lua:GetModifierPreAttack_BonusDamage()
    return self:GetAbility():GetSpecialValueFor("bonus_damage_per_instance")
end