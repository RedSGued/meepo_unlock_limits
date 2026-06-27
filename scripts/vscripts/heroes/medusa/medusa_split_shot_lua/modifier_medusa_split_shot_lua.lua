modifier_medusa_split_shot_lua = modifier_medusa_split_shot_lua or class({})
function modifier_medusa_split_shot_lua:IsPurgable() return false end
function modifier_medusa_split_shot_lua:IsPurgeException() return false end
function modifier_medusa_split_shot_lua:RemoveOnDeath() return false end
function modifier_medusa_split_shot_lua:IsHidden() return true end

function modifier_medusa_split_shot_lua:DeclareFunctions()
    return{
        MODIFIER_EVENT_ON_ATTACK,
        MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE 
    }
end

function modifier_medusa_split_shot_lua:GetRangeParticle(venomed)
    if self:GetAbility():GetSpecialValueFor("process_procs") == 1 then
        if venomed then 
            return "particles/units/heroes/hero_medusa/medusa_venom_arrow.vpcf"
        end

        for _, modifier in pairs(self:GetParent():FindAllModifiers()) do
            if modifier.GetModifierProjectileName then
                local projectile = modifier:GetModifierProjectileName()
                if projectile then return projectile end
            end
        end
    end
    return self:GetParent():GetRangedProjectileName()
end

function modifier_medusa_split_shot_lua:CustomOnAttack(event)
    if not self:GetAbility():GetToggleState() then return end
    if event.no_attack_cooldown then return end

    local attacker = event.attacker
    local target = event.target
    
    if attacker ~= self:GetParent() then return end
    if attacker:GetTeamNumber() == target:GetTeamNumber() then return end
    if attacker:PassivesDisabled() then return end

    local ability = self:GetAbility()
    local attack_range = attacker:Script_GetAttackRange() + ability:GetSpecialValueFor("split_shot_bonus_range")
    local arrow_count = ability:GetSpecialValueFor("arrow_count")
    local enemies = FindUnitsInRadius(attacker:GetTeamNumber(), attacker:GetAbsOrigin(), nil, attack_range, DOTA_UNIT_TARGET_TEAM_ENEMY, 19, DOTA_UNIT_TARGET_FLAG_CAN_BE_SEEN, 1, false)
    local attacked_enemies = 0
    local mod_venomed_volley = attacker:FindModifierByName("modifier_medusa_venomed_volley")
    local venomed = false
    if mod_venomed_volley then
        if mod_venomed_volley:GetStackCount() == 4 then
            venomed = true
        end
    end
    for _, enemy in pairs(enemies) do
        if attacked_enemies == arrow_count then break end
        if enemy == target then goto continue end
        attacked_enemies = attacked_enemies + 1
        local projectile = ProjectileManager:CreateTrackingProjectile({
            EffectName = self:GetRangeParticle(venomed),
            Ability = self:GetAbility(),
            Source = attacker,
            Target = enemy,
            iMoveSpeed = attacker:GetProjectileSpeed(),
            bIsAttack = true,
            ExtraData = {venomed = venomed, process_procs = self:GetAbility():GetSpecialValueFor("process_procs") == 1},
            bDodgeable = true
        })

        ::continue::
    end
end

function modifier_medusa_split_shot_lua:GetModifierDamageOutgoing_Percentage(data)
    if not self:GetAbility():GetToggleState() then return 0 end
    return self:GetAbility():GetSpecialValueFor("damage_modifier_tooltip") - 100
end