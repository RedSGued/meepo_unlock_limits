modifier_undying_decay_debuff_lua = modifier_undying_decay_debuff_lua or class({})

function modifier_undying_decay_debuff_lua:OnCreated(data)
    if not IsServer() then return end
    self.end_of_stack_times = {}
    self:UpdateDecayStacks(data)
    self:StartIntervalThink(FrameTime())
end

function modifier_undying_decay_debuff_lua:OnRefresh(data)
    if not IsServer() then return end
    self:UpdateDecayStacks(data)
end

function modifier_undying_decay_debuff_lua:UpdateDecayStacks(data)
    local str_steal = data.str_steal or self:GetAbility():GetSpecialValueFor("str_steal") 
    local decay_duration = data.decay_duration or self:GetAbility():GetSpecialValueFor("decay_duration")
    self:SetStackCount(self:GetStackCount() + str_steal)
    self.end_of_stack_times[decay_duration] = (self.end_of_stack_times[decay_duration] or 0) + str_steal
    self:GetParent():CalculateStatBonus(true)
end

function modifier_undying_decay_debuff_lua:UpdateAllTimes( time_delta )
    local new_end_of_stack_times = {}
    for time, str_steal in pairs(self.end_of_stack_times) do
        new_end_of_stack_times[time - time_delta] = str_steal
    end
    self.end_of_stack_times = new_end_of_stack_times
end

function modifier_undying_decay_debuff_lua:OnIntervalThink()
    self:UpdateAllTimes(FrameTime())
    for time, str_steal in pairs(self.end_of_stack_times) do
        if time <= 0 then
            self:SetStackCount(self:GetStackCount() - str_steal)
            self.end_of_stack_times[time] = nil
        end
    end
end


function modifier_undying_decay_debuff_lua:DeclareFunctions()
    local funcs = {
        MODIFIER_PROPERTY_MODEL_SCALE,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS
    }

    return funcs
end

function modifier_undying_decay_debuff_lua:GetModifierBonusStats_Strength()
    return -self:GetStackCount() 
end

function modifier_undying_decay_debuff_lua:GetModifierBonusStats_Agility()
    local ability = self:GetAbility()
    return ability:bIsUpgraded() and -self:GetStackCount() or 0
end

function modifier_undying_decay_debuff_lua:GetModifierBonusStats_Intellect()
    local ability = self:GetAbility()
    return ability:bIsUpgraded() and -self:GetStackCount() or 0
end

function modifier_undying_decay_debuff_lua:IsHidden()
    return false
end

function modifier_undying_decay_debuff_lua:IsPurgable()
    return false
end

function modifier_undying_decay_debuff_lua:IsPurgeException()
    return false
end

function modifier_undying_decay_debuff_lua:RemoveOnDeath()
    return true
end


function modifier_undying_decay_debuff_lua:GetTexture()
    return "undying_decay"
end