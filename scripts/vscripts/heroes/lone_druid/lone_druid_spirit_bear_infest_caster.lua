lone_druid_spirit_bear_infest_caster = class({})

function lone_druid_spirit_bear_infest_caster:OnSpellStart()
    if not IsServer() then return end
    local lone_druid = self.caster
    local modifier_unlock_limits_druid_special_bear_in_form = lone_druid:FindModifierByName("modifier_unlock_limits_druid_special_bear_in_form")
    if modifier_unlock_limits_druid_special_bear_in_form then
        modifier_unlock_limits_druid_special_bear_in_form:Destroy()
    end
    local modifier_unlock_limits_druid_special_bear_in_form_buff = self:GetCaster():FindModifierByName("modifier_unlock_limits_druid_special_bear_in_form_buff")
    if modifier_unlock_limits_druid_special_bear_in_form_buff then
        modifier_unlock_limits_druid_special_bear_in_form_buff:Destroy()
    end
    self:SetActivated(false)
end