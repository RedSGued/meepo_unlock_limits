modifier_silencer_blink_cooldowner = modifier_silencer_blink_cooldowner or class({})
function modifier_silencer_blink_cooldowner:IsPurgable() return false end
function modifier_silencer_blink_cooldowner:IsPurgeException() return false end
function modifier_silencer_blink_cooldowner:RemoveOnDeath() return false end
function modifier_silencer_blink_cooldowner:IsHidden() return true end

function modifier_silencer_blink_cooldowner:OnCreated(data)
    self.attack_cooldown = self:GetAbility():GetSpecialValueFor("attack_cooldown")
end

function modifier_silencer_blink_cooldowner:DeclareFunctions()
    return{
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end

function modifier_silencer_blink_cooldowner:CustomOnTakeDamage(event)
    if not IsServer() then return end
    local attacker = event.attacker
    local unit = event.unit
    local inflictor = event.inflictor

    if attacker == self:GetParent() then
        if inflictor and string.find(inflictor:GetAbilityName(), "silencer_glaives_of_wisdom_30lvl") then
            local ability = self:GetAbility()
            local cooldown_remain = ability:GetCooldownTimeRemaining()
            local new_cooldown_remain = math.max(0, cooldown_remain - self.attack_cooldown)
            if cooldown_remain >= 0 then
                ability:EndCooldown()
                if new_cooldown_remain > 0 then
                    ability:StartCooldown(new_cooldown_remain)
                end
            end
        end
    end
end