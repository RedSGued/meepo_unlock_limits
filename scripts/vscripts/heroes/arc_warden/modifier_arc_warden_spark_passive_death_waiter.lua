LinkLuaModifier("modifier_arc_warden_spark_passive", "heroes/arc_warden/modifier_arc_warden_spark_passive", 0)
LinkLuaModifier("modifier_arc_warden_spark_passive_cooldown", "heroes/arc_warden/modifier_arc_warden_spark_passive_death_waiter", 0)

modifier_arc_warden_spark_passive_death_waiter = modifier_arc_warden_spark_passive_death_waiter or class({})
function modifier_arc_warden_spark_passive_death_waiter:IsPurgable() return false end
function modifier_arc_warden_spark_passive_death_waiter:IsPurgeException() return false end
function modifier_arc_warden_spark_passive_death_waiter:RemoveOnDeath() return true end
function modifier_arc_warden_spark_passive_death_waiter:IsHidden() return true end

function modifier_arc_warden_spark_passive_death_waiter:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_MIN_HEALTH,
        MODIFIER_EVENT_ON_TAKEDAMAGE 
    }
end

function modifier_arc_warden_spark_passive_death_waiter:GetMinHealth()
	if self:GetAbility():bIsUpgraded() and self:GetParent():IsAlive() and not self:GetParent():HasModifier("modifier_arc_warden_spark_passive_cooldown") and not self:GetParent():PassivesDisabled() and not self:GetParent():HasModifier("modifier_arc_warden_tempest_double") then
		return 1
	end
	return 0
end

function modifier_arc_warden_spark_passive_death_waiter:OnTakeDamage(event)
    local parent = self:GetParent()
    if parent:PassivesDisabled() then return end
	if event.unit == parent and self:GetAbility():bIsUpgraded() and not self:GetParent():HasModifier("modifier_arc_warden_spark_passive_cooldown") and not self:GetParent():HasModifier("modifier_arc_warden_tempest_double") then
		local ability = self:GetAbility()
        local health_pct = 5
        local health = parent:GetHealth()
        local max_health = parent:GetMaxHealth()
        local pct = health / max_health * 100
        if not parent:HasModifier("modifier_arc_warden_spark_passive_cooldown") and pct <= health_pct then
            parent:AddNewModifier(parent, ability, "modifier_arc_warden_spark_passive", {duration = 3})
            parent:AddNewModifier(parent, ability, "modifier_arc_warden_spark_passive_cooldown", {duration = 60})
		end
	end
end

modifier_arc_warden_spark_passive_cooldown = class({})
function modifier_arc_warden_spark_passive_cooldown:IsHidden() return false end
function modifier_arc_warden_spark_passive_cooldown:IsDebuff() return true end
function modifier_arc_warden_spark_passive_cooldown:IsPurgable() return false end
function modifier_arc_warden_spark_passive_cooldown:IsPurgeException() return false end
function modifier_arc_warden_spark_passive_cooldown:IsStunDebuff() return false end
function modifier_arc_warden_spark_passive_cooldown:RemoveOnDeath() return false end
function modifier_arc_warden_spark_passive_cooldown:DestroyOnExpire() return true end