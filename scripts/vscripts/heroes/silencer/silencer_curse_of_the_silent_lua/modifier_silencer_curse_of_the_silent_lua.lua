modifier_silencer_curse_of_the_silent_lua = modifier_silencer_curse_of_the_silent_lua or class({})
function modifier_silencer_curse_of_the_silent_lua:IsPurgable() return self:GetAbility():GetSpecialValueFor("undispellable") == 0 end
function modifier_silencer_curse_of_the_silent_lua:IsPurgeException() return self:GetAbility():GetSpecialValueFor("undispellable") == 0 end
function modifier_silencer_curse_of_the_silent_lua:RemoveOnDeath() return true end
function modifier_silencer_curse_of_the_silent_lua:DestroyOnExpire() return true end
function modifier_silencer_curse_of_the_silent_lua:IsHidden() return false end
function modifier_silencer_curse_of_the_silent_lua:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_silencer_curse_of_the_silent_lua:OnCreated()
    self.move_slow = self:GetAbility():GetSpecialValueFor("movespeed")
    self.application_damage = self:GetAbility():GetSpecialValueFor("application_damage")
    if not IsServer() then return end
    self.damage_cooldown = 0
    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = self.application_damage,
        damage_type = self:GetAbility():GetAbilityDamageType(),
        ability = self:GetAbility()
    })
    self.interval = FrameTime()
    self:StartIntervalThink(self.interval)
    self:OnIntervalThink()
end

function modifier_silencer_curse_of_the_silent_lua:OnRefresh()
    self:OnCreated()
end

function modifier_silencer_curse_of_the_silent_lua:GetEffectName()
    return "particles/units/heroes/hero_silencer/silencer_curse.vpcf"
end
  
function modifier_silencer_curse_of_the_silent_lua:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end

function modifier_silencer_curse_of_the_silent_lua:ShouldUseOverheadOffset()
    return true
end

function modifier_silencer_curse_of_the_silent_lua:OnRefresh(data)
    if not IsServer() then return end
end

function modifier_silencer_curse_of_the_silent_lua:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_silencer_curse_of_the_silent_lua:GetModifierMoveSpeedBonus_Percentage()
    return self.move_slow
end

function modifier_silencer_curse_of_the_silent_lua:CustomOnAbilityFullyCast(event)
    local ability = event.ability
    local unit = event.unit
    if unit == self:GetParent() and not ability:IsItem() then
        local penalty_duration = self:GetAbility():GetSpecialValueFor("penalty_duration")
        self:SetDuration(self:GetRemainingTime() + penalty_duration, true)

        -- unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_silence", {duration = duration * (1 - unit:GetStatusResistance())})
    end
end

function modifier_silencer_curse_of_the_silent_lua:CheckState()
    return {
        
    }
end

function modifier_silencer_curse_of_the_silent_lua:OnDestroy()
    if not IsServer() then return end
end

function modifier_silencer_curse_of_the_silent_lua:OnIntervalThink()
    local enemy = self:GetParent()
    local silenced = false
    for _, modifier in pairs(enemy:FindAllModifiers()) do
        if modifier.CheckState then
            local states = modifier:CheckState()
            if states and states[MODIFIER_STATE_SILENCED] then
                self:SetDuration(self:GetRemainingTime() + self.interval, true)
                silenced = true
            end
        elseif modifier.CheckStateToTable then
            local states = {}
            modifier:CheckStateToTable(states)
            if states[tostring(MODIFIER_STATE_SILENCED)] then
                self:SetDuration(self:GetRemainingTime() + self.interval, true)
                silenced = true
            end
        end
    end
    if self.damage_cooldown > 0 then 
        self.damage_cooldown = self.damage_cooldown - self.interval
        return
    end
    self.damage_cooldown = 0.5
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    local damage = ability:GetSpecialValueFor("damage")
    if silenced then
        damage = damage * ability:GetSpecialValueFor("penalty_multiplier")
    end
    ApplyDamage({
        victim = enemy,
        attacker = caster,
        damage = damage,
        damage_type = ability:GetAbilityDamageType(),
        ability = ability
    })
end