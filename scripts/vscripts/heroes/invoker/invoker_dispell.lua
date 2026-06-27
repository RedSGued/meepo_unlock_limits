invoker_dispell = class({})

LinkLuaModifier( "modifier_invoker_dispell", "heroes/invoker/invoker_dispell", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_invoker_dispell_active", "heroes/invoker/invoker_dispell", LUA_MODIFIER_MOTION_NONE )

function invoker_dispell:GetIntrinsicModifierName()
    return "modifier_invoker_dispell"
end

function invoker_dispell:IsRefreshable()
    return false
end

function invoker_dispell:Spawn()
    if not IsServer() then
        return
    end
    Timers:CreateTimer(0.1,function()
        self:SetHidden(false)
        if IsInToolsMode() then
            self:SetLevel(1)
        end
    end)
end

modifier_invoker_dispell = class({})
--Classifications template
function modifier_invoker_dispell:IsHidden()
    return true
end

function modifier_invoker_dispell:IsDebuff()
    return false
end

function modifier_invoker_dispell:IsPurgable()
    return false
end

function modifier_invoker_dispell:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_dispell:IsStunDebuff()
    return false
end

function modifier_invoker_dispell:RemoveOnDeath()
    return false
end

function modifier_invoker_dispell:DestroyOnExpire()
    return false
end

function modifier_invoker_dispell:OnCreated()
    if not IsServer() then
        return
    end
    self.present = self:GetAbility():GetSpecialValueFor("present")
    self.duration = self:GetAbility():GetSpecialValueFor("duration")
end

function modifier_invoker_dispell:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_PROPERTY_MIN_HEALTH
    }
end

function modifier_invoker_dispell:CustomOnTakeDamage(data)
    if data.unit == self:GetParent() and (data.attacker:IsControllableByAnyPlayer() or data.attacker:IsBuilding()) and self:GetAbility():IsCooldownReady() and self:GetParent():IsRealHero() then
        if self:GetParent():GetHealthPercent() < self.present then
            self:GetParent():Purge(false, true, false, true, true)
            self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_invoker_dispell_active", {duration = self.duration})
            self:GetAbility():UseResources(false, false, false, true)
        end
    end
end

function modifier_invoker_dispell:GetMinHealth()
    if self:GetAbility():IsCooldownReady() and self:GetParent():IsRealHero() then
        return 1
    end
end

modifier_invoker_dispell_active = class({})
--Classifications template
function modifier_invoker_dispell_active:IsHidden()
    return false
end

function modifier_invoker_dispell_active:IsDebuff()
    return false
end

function modifier_invoker_dispell_active:IsPurgable()
    return false
end

function modifier_invoker_dispell_active:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_dispell_active:IsStunDebuff()
    return false
end

function modifier_invoker_dispell_active:RemoveOnDeath()
    return true
end

function modifier_invoker_dispell_active:DestroyOnExpire()
    return true
end

function modifier_invoker_dispell_active:OnCreated()
    if not IsServer() then
        return
    end
    self:StartIntervalThink(FrameTime())
end

function modifier_invoker_dispell_active:OnIntervalThink()
    self:GetParent():Purge(false, true, false, true, true)
end

function modifier_invoker_dispell_active:OnDestroy()
    if not IsServer() then
        return
    end
    local pcf = ParticleManager:CreateParticle("particles/items5_fx/magic_lamp.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(pcf, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(pcf, 2, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(pcf)
    self:GetParent():HealWithParams(self:GetParent():GetMaxHealth() * self:GetAbility():GetSpecialValueFor("heal") / 100, self:GetAbility(), false, false, self:GetParent(), false)
    self:GetParent():GiveMana(self:GetParent():GetMaxMana() * 0.5)
    EmitSoundOn("DOTA_Item.MagicLamp.Cast", self:GetParent())
end

function modifier_invoker_dispell_active:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true
    }
end

function modifier_invoker_dispell_active:GetStatusEffectName()
    return "particles/status_fx/status_effect_wraithking_ghosts.vpcf"
end

function modifier_invoker_dispell_active:StatusEffectPriority()
    return 10
end

function modifier_invoker_dispell_active:GetEffectName()
    return "particles/units/heroes/hero_skeletonking/wraith_king_ghosts_ambient.vpcf"
end

function modifier_invoker_dispell_active:GetEffectAttachType()
    return PATTACH_POINT_FOLLOW
end

function modifier_invoker_dispell_active:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_invoker_dispell_active:GetModifierMoveSpeedBonus_Percentage()
    return self:GetAbility():GetSpecialValueFor("bonus_ms")
end