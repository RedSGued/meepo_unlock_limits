modifier_unlock_limits_druid_special = class({})
function modifier_unlock_limits_druid_special:IsHidden() return true end
function modifier_unlock_limits_druid_special:IsPurgable() return false end
function modifier_unlock_limits_druid_special:IsPurgeException() return false end
function modifier_unlock_limits_druid_special:RemoveOnDeath() return false end
function modifier_unlock_limits_druid_special:DestroyOnExpire() return false end
function modifier_unlock_limits_druid_special:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
    }
end

function modifier_unlock_limits_druid_special:CustomOnAbilityFullyCast(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    if params.ability:GetName() == "lone_druid_spirit_bear" or params.ability:GetName() == "lone_druid_spirit_bear_30lvl" then
        local lone_druid_spirit_bear = self:GetParent():FindAbilityByName("lone_druid_spirit_bear")
        if lone_druid_spirit_bear and lone_druid_spirit_bear:bIsUpgraded() then
            self:GetParent():AddNewModifier(self:GetParent(), params.ability, "modifier_unlock_limits_druid_special_bear_in_form", {})
        end
    end
end

function modifier_unlock_limits_druid_special:GetModifierStatusResistanceStacking()
    local lone_druid_true_form = self:GetParent():FindAbilityByName("lone_druid_true_form")
    if lone_druid_true_form and lone_druid_true_form:bIsUpgraded() and self:GetParent():HasModifier("modifier_lone_druid_true_form") then
        return 50
    end
end

function modifier_unlock_limits_druid_special:CustomOnTakeDamage(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    if params.attacker == self:GetParent() then return end
    if self:GetParent():HasModifier("modifier_unlock_limits_druid_special_roar_cooldown") then return end
    if self:GetParent():IsIllusion() then return end
    if self:GetParent():GetHealthPercent() <= 30 then
        local lone_druid_savage_roar_30lvl = self:GetParent():FindAbilityByName("lone_druid_savage_roar_30lvl")
        if lone_druid_savage_roar_30lvl and lone_druid_savage_roar_30lvl:bIsUpgraded() then
            lone_druid_savage_roar_30lvl:OnSpellStart()
            self:GetParent():AddNewModifier(self:GetParent(), lone_druid_savage_roar_30lvl, "modifier_unlock_limits_druid_special_roar_cooldown", {duration = 30})
        end
    end
end

function modifier_unlock_limits_druid_special:IsAura()
    local lone_druid_spirit_link = self:GetParent():FindAbilityByName("lone_druid_spirit_link")
    if lone_druid_spirit_link and lone_druid_spirit_link:bIsUpgraded() then
        return true
    end
    return false
end

function modifier_unlock_limits_druid_special:GetModifierAura()
    return "modifier_unlock_limits_druid_special_aura"
end

function modifier_unlock_limits_druid_special:GetAuraRadius()
    return -1
end

function modifier_unlock_limits_druid_special:IsAuraActiveOnDeath() return true end

function modifier_unlock_limits_druid_special:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_unlock_limits_druid_special:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_unlock_limits_druid_special:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD
end

function modifier_unlock_limits_druid_special:GetAuraEntityReject(target)
	if not IsServer() then return end
    if target:GetClassname() == "npc_dota_lone_druid_bear" or target:HasModifier("modifier_lone_druid_spirit_link") or target == self:GetCaster() then
        return false
    end
    return true
end

modifier_unlock_limits_druid_special_aura = class({})
function modifier_unlock_limits_druid_special_aura:IsHidden() return true end
function modifier_unlock_limits_druid_special_aura:IsPurgable() return false end
function modifier_unlock_limits_druid_special_aura:IsPurgeException() return false end
function modifier_unlock_limits_druid_special_aura:RemoveOnDeath() return false end
function modifier_unlock_limits_druid_special_aura:CustomOnAttackLanded(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end
    local direction = params.target:GetAbsOrigin() - self:GetParent():GetAbsOrigin()
    direction.z = 0
    direction = direction:Normalized()
    params.target:AddNewModifier(
        self:GetCaster(),
        self,
        "modifier_generic_knockback_lua",
        {
            direction_x = direction.x,
            direction_y = direction.y,
            distance = 50,
            duration = 0.2,
        }
    )
end