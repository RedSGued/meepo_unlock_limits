lone_druid_spirit_bear_30lvl = class({})

function lone_druid_spirit_bear_30lvl:OnStolen(hSourceAbility)
    if hSourceAbility:GetAbilityName() == "lone_druid_spirit_bear_30lvl" then
        self.modifier_unlock_limits_druid_special = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_unlock_limits_druid_special", {})
        self.lone_druid_spirit_bear = self:GetCaster():AddAbility("lone_druid_spirit_bear")
        self.lone_druid_spirit_bear:SetHidden(true)
    end
end

function lone_druid_spirit_bear_30lvl:OnUnStolen()
    if self.modifier_unlock_limits_druid_special then
        self.modifier_unlock_limits_druid_special:Destroy()
        self:GetCaster():RemoveAbilityByHandle(self.lone_druid_spirit_bear)
    end
end

function lone_druid_spirit_bear_30lvl:OnSpellStart()
    if not IsServer() then return end
    local lone_druid_spirit_bear = self:GetCaster():FindAbilityByName("lone_druid_spirit_bear")
    if lone_druid_spirit_bear then
        lone_druid_spirit_bear:SetLevel(self:GetLevel())
        lone_druid_spirit_bear:OnSpellStart()
    end
end