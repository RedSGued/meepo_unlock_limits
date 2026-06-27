arc_warden_tempest_disabsorb = arc_warden_tempest_disabsorb or class({})

function arc_warden_tempest_disabsorb:Spawn()
    if not IsServer() then return end
    self:SetLevel(1)
end

function arc_warden_tempest_disabsorb:IsStealable()
	return false
end

function arc_warden_tempest_disabsorb:OnSpellStart()
    local hp_pct = self:GetCaster():GetHealth() / self:GetCaster():GetMaxHealth()
    local buff = self:GetCaster():FindModifierByName("modifier_arc_warden_tempest_absorb_buff")
    local duration = 0
    if buff then 
        duration = buff:GetRemainingTime()
        buff:Destroy() 
    end
    self:GetCaster():SetHealth(math.max(1, self:GetCaster():GetMaxHealth() * hp_pct))
    local tempest_abi = self:GetCaster():FindAbilityByName('arc_warden_tempest_double_lua')
    if tempest_abi then
        self:GetCaster():SetCursorPosition(self:GetCaster():GetAbsOrigin())
        tempest_abi:OnSpellStart(true, duration)
        tempest_abi:SetActivated(true)
    end
    local tempest = self:GetCaster():GetTempest()
    tempest:SetHealth(math.max(1, tempest:GetMaxHealth() * hp_pct))
    FindClearSpaceForUnit(tempest, self:GetCaster():GetAbsOrigin(), true)
end