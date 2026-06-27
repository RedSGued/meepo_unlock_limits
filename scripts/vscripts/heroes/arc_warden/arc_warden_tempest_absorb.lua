LinkLuaModifier("modifier_arc_warden_tempest_absorb_merger", "heroes/arc_warden/modifier_arc_warden_tempest_absorb_merger", 0)

arc_warden_tempest_absorb = arc_warden_tempest_absorb or class({})

function arc_warden_tempest_absorb:IsStealable()
	return false
end

function arc_warden_tempest_absorb:GetAOERadius()
    return self:GetSpecialValueFor("max_absorb_range")
end

function arc_warden_tempest_absorb:CastFilterResult()
    if self.tempest and self.tempest:GetHealth() > 0 then
        if (self.tempest:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Length2D() > self:GetSpecialValueFor("max_absorb_range") then
            return UF_FAIL_CUSTOM
        end
        return UF_SUCCESS
    end
    return UF_FAIL_CUSTOM
end

function arc_warden_tempest_absorb:GetCustomCastError()
    if not self.tempest or self.tempest:IsNull() then
        return "#tempest_not_summoned"
    end
    if self.tempest and not self.tempest:IsNull() and self.tempest:GetHealth() == 0 then
        return "#tempest_dead"
    end
    if (self.tempest:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Length2D() > self:GetSpecialValueFor("max_absorb_range") then
        return "#tempest_to_far"
    end
end

function arc_warden_tempest_absorb:Spawn()
    if not IsServer() then return end
    -- Timers:CreateTimer(FrameTime(), function()
    --     self.disabsorb_ability = self:GetCaster():AddAbility("arc_warden_tempest_disabsorb")
    -- end)
end

function arc_warden_tempest_absorb:Precache(ctx)
    PrecacheResource("particle", "particles/arc_warden_absorb/absorb_merger.vpcf", ctx)
    PrecacheResource("particle", "particles/arc_warden_absorb/merger_charge.vpcf", ctx)
    PrecacheResource("particle", "particles/arc_warden_absorb/charge_rune.vpcf", ctx)
    PrecacheResource("model", "models/arc_warden/hero/arc_warden_mixed.vmdl", ctx)
end

function arc_warden_tempest_absorb:OnSpellStart()
    local caster = self:GetCaster()
    local tempest = caster:GetTempest()

    caster:AddNewModifier(caster, self, "modifier_arc_warden_tempest_absorb_merger", {})
    tempest:AddNewModifier(caster, self, "modifier_arc_warden_tempest_absorb_merger", {})
    caster:SwapAbilities("arc_warden_tempest_absorb", "arc_warden_tempest_disabsorb", false, true)

    local tempest_abi = self:GetCaster():FindAbilityByName('arc_warden_tempest_double_lua')
    if tempest_abi then
        tempest_abi:SetActivated(false)
    end
end

function arc_warden_tempest_absorb:OnProjectileHit(hTarget, vLocation)
    if not hTarget then return end
    self:GetCaster():PerformAttack(hTarget, false, true, true, false, false, true, false)
    ApplyDamage({
        victim = hTarget,
        attacker = self:GetCaster(),
        damage = self:GetCaster():GetAverageTrueAttackDamage(nil) * 0.5,
        damage_type = DAMAGE_TYPE_PHYSICAL,
    })
end