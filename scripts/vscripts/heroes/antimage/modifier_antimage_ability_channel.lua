modifier_antimage_ability_channel = class({})
--Classifications template
function modifier_antimage_ability_channel:IsHidden()
    return not IsInToolsMode()
end

function modifier_antimage_ability_channel:IsDebuff()
    return false
end

function modifier_antimage_ability_channel:IsPurgable()
    return false
end

function modifier_antimage_ability_channel:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_antimage_ability_channel:IsStunDebuff()
    return false
end

function modifier_antimage_ability_channel:RemoveOnDeath()
    return true
end

function modifier_antimage_ability_channel:DestroyOnExpire()
    return true
end

function modifier_antimage_ability_channel:OnCreated(data)
    if not IsServer() then
        return
    end
    self.mod = self:GetCaster():FindModifierByName("modifier_antimage_rage")
    self.pcf = ParticleManager:CreateParticle("particles/demon_antimage/blink/energy_collect/energy_collect_core.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(self.pcf, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    EmitSoundOn("blink_cast", self:GetParent())
    self.ability = self:GetParent():FindAbilityByName("antimage_end_spell_cast")
    self.ability:SetLevel(self:GetAbility():GetLevel())
    self.ability:StartCooldown(0.1)
    self:GetParent():SwapAbilities("antimage_end_spell_cast", self:GetAbility():GetAbilityName(), true, false)
    self.current = 0
    if data.max_rage then
        self.max = data.max_rage
    end
    self:StartIntervalThink(FrameTime())
end

function modifier_antimage_ability_channel:OnIntervalThink()
    local pass = true
    for _,mod in pairs(self:GetParent():FindAllModifiers()) do
        if mod ~= self then
            local t = {}
            mod:CheckStateToTable(t)
            if t[MODIFIER_STATE_STUNNED] or t[MODIFIER_STATE_ROOTED] or t[MODIFIER_STATE_TETHERED] or t[MODIFIER_STATE_HEXED] or self:GetParent():IsStunned() or self:GetParent():IsHexed() or self:GetParent():IsSilenced() then
                pass = false
                break
            end
        end
    end
    if pass then
        self.current = self.current + 1
        self.mod:DecrementStackCount()
        if self.current >= self.max or self:GetParent().RageMod:GetStackCount() == 0 then
            self.active = true
            self:Destroy()
        end
    else
        self.active = false
        self:Destroy()
    end
end

function modifier_antimage_ability_channel:OnDestroy()
    if not IsServer() then
        return
    end
    if self.active then
        self:GetParent():SwapAbilities("antimage_end_spell_cast", self:GetAbility():GetAbilityName(), false, true)
        self:GetAbility():CastAbility(self.current)
    else
        self:GetParent():SwapAbilities("antimage_end_spell_cast", self:GetAbility():GetAbilityName(), false, true)
        self:GetParent().RageMod:SetStackCount(self:GetParent().RageMod:GetStackCount() + self.current)
    end
    ParticleManager:DestroyParticle(self.pcf, false)
	ParticleManager:ReleaseParticleIndex(self.pcf)
end

function modifier_antimage_ability_channel:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
    }
end