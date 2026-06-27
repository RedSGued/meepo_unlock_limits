LinkLuaModifier("modifier_zuus_lightning_hands_lua", "heroes/zuus/zuus_arc_lightning_lua/zuus_lightning_hands_lua", 0)

zuus_lightning_hands_lua = zuus_lightning_hands_lua or class({})

function zuus_lightning_hands_lua:Spawn()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if not caster:IsRealHero() then
        local parent = caster:GetOwnerEntity()
        parent = parent:GetAssignedHero()
        local ability_main = parent:FindAbilityByName("zuus_lightning_hands_lua")
        if ability_main:GetToggleState() ~= self:GetToggleState() then
            self:ToggleAbility()
        end
    end
end

function zuus_lightning_hands_lua:ResetToggleOnRespawn()
    return false
end

function zuus_lightning_hands_lua:OnToggle()
    local caster = self:GetCaster()
    if self:GetToggleState() then
        caster:AddNewModifier(caster, self, "modifier_zuus_lightning_hands_lua", {})
    else
        caster:RemoveModifierByName("modifier_zuus_lightning_hands_lua")
    end
end

modifier_zuus_lightning_hands_lua = modifier_zuus_lightning_hands_lua or class({})
function modifier_zuus_lightning_hands_lua:IsPurgable() return false end
function modifier_zuus_lightning_hands_lua:IsPurgeException() return false end
function modifier_zuus_lightning_hands_lua:RemoveOnDeath() return false end
function modifier_zuus_lightning_hands_lua:IsHidden() return true end

function modifier_zuus_lightning_hands_lua:DeclareFunctions()
    return{
        MODIFIER_EVENT_ON_ATTACK_LANDED 
    }
end

function modifier_zuus_lightning_hands_lua:CustomOnAttackLanded(event)
    if not IsServer() then return end
    local attacker = event.attacker
    local enemy = event.target
    local parent = self:GetParent()
    if parent == attacker and (enemy:IsHero() or enemy:IsCreep()) then
        local arc_Lightning_ability = parent:FindAbilityByName("zuus_arc_lightning_lua")
        local hands_ability = self:GetAbility()
        local main_pct = hands_ability:GetSpecialValueFor("arc_lightning_damage_pct")
        local illu_pct = hands_ability:GetSpecialValueFor("arc_lightning_damage_illusion_pct")
        local pct = parent:IsRealHero() and main_pct or illu_pct

        arc_Lightning_ability:CreateLightning(enemy, pct/100)
    end
end