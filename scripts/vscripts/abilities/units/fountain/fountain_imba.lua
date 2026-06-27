LinkLuaModifier("modifier_fountain_imba", "abilities/units/fountain/fountain_imba", LUA_MODIFIER_MOTION_NONE)

fountain_imba = fountain_imba or class({})

function fountain_imba:Spawn()
	if not IsServer() then return end
	self:SetLevel(1)
end

function fountain_imba:GetIntrinsicModifierName()
    return "modifier_fountain_imba"
end

modifier_fountain_imba = modifier_fountain_imba or class({})
function modifier_fountain_imba:IsPurgable() return false end
function modifier_fountain_imba:IsPurgeException() return false end
function modifier_fountain_imba:RemoveOnDeath() return false end
function modifier_fountain_imba:IsHidden() return true end
function modifier_fountain_imba:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_OVERRIDE_ATTACK_MAGICAL,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE 
    }
end

function modifier_fountain_imba:GetOverrideAttackMagical()
    return 1
end

function modifier_fountain_imba:GetModifierTotalDamageOutgoing_Percentage(event)
    local attacker = event.attacker
    local target = event.target
    if event.inflictor and event.inflictor == self:GetAbility() then return 0 end
    target:AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_break", {duration = 2})
    ApplyDamage({ victim = target,  attacker = attacker,  damage = attacker:GetAverageTrueAttackDamage(nil), ability = self:GetAbility(), damage_type = DAMAGE_TYPE_PURE, damage_flags = DOTA_DAMAGE_FLAG_BYPASSES_ALL_BLOCK + DOTA_DAMAGE_FLAG_NO_DAMAGE_MULTIPLIERS })
    return -100
end