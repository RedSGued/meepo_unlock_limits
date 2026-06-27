modifier_zuus_static_field_lua = modifier_zuus_static_field_lua or class({})
function modifier_zuus_static_field_lua:IsPurgable() return false end
function modifier_zuus_static_field_lua:IsPurgeException() return false end
function modifier_zuus_static_field_lua:RemoveOnDeath() return false end
function modifier_zuus_static_field_lua:IsHidden() return false end

function modifier_zuus_static_field_lua:DeclareFunctions()
    return{
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end

function modifier_zuus_static_field_lua:CustomOnTakeDamage(event)
    if not IsServer() then return end
    if self:GetCaster():PassivesDisabled() then return end
    local attacker = event.attacker
    local target = event.unit
    if not (target:IsHero() or target:IsCreep()) then return end
    local damage_health_pct_max_close = self:GetAbility():GetSpecialValueFor("damage_health_pct_max_close")
    local damage_health_pct_min_close = self:GetAbility():GetSpecialValueFor("damage_health_pct_min_close")
    local distance_threshold_max = self:GetAbility():GetSpecialValueFor("distance_threshold_max")
    local distance_threshold_min = self:GetAbility():GetSpecialValueFor("distance_threshold_min")
    local damage_health_pct = self:GetAbility():GetSpecialValueFor("damage_health_pct")
    local damage_per_metr = (damage_health_pct_max_close - damage_health_pct_min_close) / (distance_threshold_max - distance_threshold_min)
    local inflictor = event.inflictor
    if attacker == self:GetParent() and target:GetTeamNumber() ~= self:GetParent():GetTeamNumber() then
        if (inflictor and not inflictor:IsItem() and inflictor ~= self:GetAbility()) or not inflictor then
            local distance = (attacker:GetAbsOrigin() - target:GetAbsOrigin()):Length2D()
            local damage
            if damage_health_pct_max_close ~= 0 then
                distance = max(min(distance, distance_threshold_max), distance_threshold_min)
                local delta = (damage_health_pct_max_close - damage_health_pct_min_close) / (distance_threshold_max - distance_threshold_min)
                damage_health_pct = damage_health_pct_min_close + (1200 - distance) * delta
            end
            damage = damage_health_pct / 100 * target:GetMaxHealth()
            ApplyDamage({
                attacker = attacker,
                victim = target,
                ability = self:GetAbility(),
                damage = damage,
                damage_type = self:GetAbility():GetAbilityDamageType()
            })
        end
    end
    return 0
end