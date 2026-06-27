modifier_silencer_curse_of_the_silent_no_mag_dmg = modifier_silencer_curse_of_the_silent_no_mag_dmg or class({})
function modifier_silencer_curse_of_the_silent_no_mag_dmg:IsPurgable() return false end
function modifier_silencer_curse_of_the_silent_no_mag_dmg:IsPurgeException() return false end
function modifier_silencer_curse_of_the_silent_no_mag_dmg:RemoveOnDeath() return false end
function modifier_silencer_curse_of_the_silent_no_mag_dmg:IsHidden() return true end

function modifier_silencer_curse_of_the_silent_no_mag_dmg:OnCreated(data)
    self.health_threshold = self:GetAbility():GetSpecialValueFor("health_threshold")
end

function modifier_silencer_curse_of_the_silent_no_mag_dmg:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE 
    }
end

function modifier_silencer_curse_of_the_silent_no_mag_dmg:GetModifierIncomingDamage_Percentage(event)
    local inflictor = event.inflictor
    local health_pct = self:GetParent():GetHealth() / self:GetParent():GetMaxHealth() * 100
    if inflictor and not inflictor:IsItem() and health_pct < self.health_threshold then
        return -100
    end
    return 0
end