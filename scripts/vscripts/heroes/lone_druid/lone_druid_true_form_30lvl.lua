lone_druid_true_form_30lvl = class({})

function lone_druid_true_form_30lvl:OnStolen(hSourceAbility)
    if hSourceAbility:GetAbilityName() == "lone_druid_true_form_30lvl" then
        self.modifier_unlock_limits_druid_special = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_unlock_limits_druid_special", {})
        self.lone_druid_true_form = self:GetCaster():AddAbility("lone_druid_true_form")
        self.lone_druid_true_form:SetHidden(true)
    end
end

function lone_druid_true_form_30lvl:OnUnStolen()
    if self.modifier_unlock_limits_druid_special then
        self.modifier_unlock_limits_druid_special:Destroy()
        self:GetCaster():RemoveAbilityByHandle(self.lone_druid_true_form)
    end
end

function lone_druid_true_form_30lvl:OnSpellStart()
    if not IsServer() then return end
    local lone_druid_true_form = self:GetCaster():FindAbilityByName("lone_druid_true_form")
    if lone_druid_true_form then
        lone_druid_true_form:SetLevel(self:GetLevel())
        lone_druid_true_form:OnSpellStart()
    end
end