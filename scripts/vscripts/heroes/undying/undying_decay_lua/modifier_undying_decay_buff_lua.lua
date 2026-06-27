modifier_undying_decay_buff_lua = modifier_undying_decay_buff_lua or class({})

function modifier_undying_decay_buff_lua:OnCreated(data)
    if not IsServer() then return end
    self.end_of_stack_times = {}
    self:UpdateDecayStacks(data)
    self:StartIntervalThink(FrameTime())
end

function modifier_undying_decay_buff_lua:OnRefresh(data)
    if not IsServer() then return end
    self:UpdateDecayStacks(data)
end

function modifier_undying_decay_buff_lua:UpdateDecayStacks(data)
    local str_steal = data.str_steal or self:GetAbility():GetSpecialValueFor("str_steal") 
    local decay_duration = data.decay_duration or self:GetAbility():GetSpecialValueFor("decay_duration")
    collector_modifier = self:GetParent():FindModifierByName("modifier_undying_infect_hero_stack_collector")
    if collector_modifier then
        collector_modifier:UpdateStacks(str_steal)
    end

    self:SetStackCount(self:GetStackCount() + str_steal)
    self.end_of_stack_times[decay_duration] = (self.end_of_stack_times[decay_duration] or 0) + str_steal
    self:GetParent():CalculateStatBonus(true)
end

function modifier_undying_decay_buff_lua:UpdateAllTimes( time_delta )
    local new_end_of_stack_times = {}
    for time, str_steal in pairs(self.end_of_stack_times) do
        new_end_of_stack_times[time - time_delta] = str_steal
    end
    self.end_of_stack_times = new_end_of_stack_times
end

function modifier_undying_decay_buff_lua:OnIntervalThink()
    self:UpdateAllTimes(FrameTime())
    for time, str_steal in pairs(self.end_of_stack_times) do
        if time <= 0 then
            self:SetStackCount(self:GetStackCount() - str_steal)
            self.end_of_stack_times[time] = nil
        end
    end
end

function modifier_undying_decay_buff_lua:DeclareFunctions()
    local funcs = {
        MODIFIER_PROPERTY_MODEL_SCALE,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS
    }

    return funcs
end

function modifier_undying_decay_buff_lua:GetModifierBonusStats_Strength()
    return self:GetStackCount() 
end

function modifier_undying_decay_buff_lua:GetModifierBonusStats_Agility()
    local ability = self:GetAbility()
    return ability:bIsUpgraded() and self:GetStackCount() or 0
end

function modifier_undying_decay_buff_lua:GetModifierBonusStats_Intellect()
    local ability = self:GetAbility()
    return ability:bIsUpgraded() and self:GetStackCount() or 0
end

function modifier_undying_decay_buff_lua:GetModifierModelScale()
    return self:GetStackCount() * self:GetAbility():GetSpecialValueFor("str_scale_up")
end

function modifier_undying_decay_buff_lua:GetEffectName()
    return "particles/units/heroes/hero_undying/undying_decay_strength_buff.vpcf"
end

function modifier_undying_decay_buff_lua:IsHidden()
    return false
end

function modifier_undying_decay_buff_lua:IsPurgable()
    return false
end

function modifier_undying_decay_buff_lua:IsPurgeException()
    return false
end

function modifier_undying_decay_buff_lua:RemoveOnDeath()
    return true
end


function modifier_undying_decay_buff_lua:GetTexture()
    return "undying_decay"
end