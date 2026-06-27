LinkLuaModifier("modifier_fountain_regeneration_aura", "abilities/units/fountain/fountain_regeneration", 0)
LinkLuaModifier("modifier_fountain_regeneration", "abilities/units/fountain/fountain_regeneration", 0)

fountain_regeneration = fountain_regeneration or class({})

function fountain_regeneration:Spawn()
	if not IsServer() then return end
	self:SetLevel(1)
end

function fountain_regeneration:GetIntrinsicModifierName()
    return "modifier_fountain_regeneration_aura"
end

modifier_fountain_regeneration_aura = modifier_fountain_regeneration_aura or class({})
function modifier_fountain_regeneration_aura:IsPurgable() return false end
function modifier_fountain_regeneration_aura:IsPurgeException() return false end
function modifier_fountain_regeneration_aura:RemoveOnDeath() return false end
function modifier_fountain_regeneration_aura:IsHidden() return true end

function modifier_fountain_regeneration_aura:IsAura()
    return true
end

function modifier_fountain_regeneration_aura:GetAuraRadius()
    return 1300
end

function modifier_fountain_regeneration_aura:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_NONE 
end

function modifier_fountain_regeneration_aura:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_FRIENDLY 
end

function modifier_fountain_regeneration_aura:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO 
end

function modifier_fountain_regeneration_aura:GetAuraDuration()
    return FrameTime()
end

function modifier_fountain_regeneration_aura:GetModifierAura()
    return "modifier_fountain_regeneration"
end

modifier_fountain_regeneration = modifier_fountain_regeneration or class({})
function modifier_fountain_regeneration:IsPurgable() return false end
function modifier_fountain_regeneration:IsPurgeException() return false end
function modifier_fountain_regeneration:RemoveOnDeath() return true end
function modifier_fountain_regeneration:IsHidden() return false end

function modifier_fountain_regeneration:GetTexture()
    return "rune_regen"
end

function modifier_fountain_regeneration:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE
    }
end

function modifier_fountain_regeneration:GetModifierConstantHealthRegen()
    return self:GetParent():GetMaxHealth() * self:GetAbility():GetSpecialValueFor("health_regen_pct") / 100
end

function modifier_fountain_regeneration:GetModifierConstantManaRegen()
    return self:GetParent():GetMaxMana() * self:GetAbility():GetSpecialValueFor("mana_regen_pct") / 100
end

function modifier_fountain_regeneration:GetModifierIncomingDamage_Percentage()
    return -self:GetAbility():GetSpecialValueFor("incoming_reduction_pct")
end

function modifier_fountain_regeneration:GetModifierTotalDamageOutgoing_Percentage()
    return -self:GetAbility():GetSpecialValueFor("incoming_reduction_pct")
end