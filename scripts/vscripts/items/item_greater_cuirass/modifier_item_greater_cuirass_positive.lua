LinkLuaModifier("modifier_item_greater_cuirass_positive", "items/item_greater_cuirass/modifier_item_greater_cuirass_positive", 0)

modifier_item_greater_cuirass_positive_aura = modifier_item_greater_cuirass_positive_aura or class({})
function modifier_item_greater_cuirass_positive_aura:IsPurgable() return false end
function modifier_item_greater_cuirass_positive_aura:IsPurgeException() return false end
function modifier_item_greater_cuirass_positive_aura:RemoveOnDeath() return false end
function modifier_item_greater_cuirass_positive_aura:IsHidden() return true end

function modifier_item_greater_cuirass_positive_aura:OnCreated()
    local ability = self:GetAbility() 
    self.aura_radius = ability:GetCastRange(Vector(), nil)
    -- self.aura_radius = 125
end

function modifier_item_greater_cuirass_positive_aura:IsAura(data)
    return true
end

function modifier_item_greater_cuirass_positive_aura:IsAuraActiveOnDeath(data)
    return false
end

function modifier_item_greater_cuirass_positive_aura:GetAuraDuration()
    return 0.5
end

function modifier_item_greater_cuirass_positive_aura:GetAuraRadius()
    return self.aura_radius
end

function modifier_item_greater_cuirass_positive_aura:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_NONE 
end

function modifier_item_greater_cuirass_positive_aura:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_item_greater_cuirass_positive_aura:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HEROES_AND_CREEPS + DOTA_UNIT_TARGET_BUILDING
end

function modifier_item_greater_cuirass_positive_aura:GetAuraEntityReject(hEntity)
    return false
end

function modifier_item_greater_cuirass_positive_aura:GetModifierAura()
    return "modifier_item_greater_cuirass_positive"
end

modifier_item_greater_cuirass_positive = modifier_item_greater_cuirass_positive or class({})
function modifier_item_greater_cuirass_positive:IsPurgable() return false end
function modifier_item_greater_cuirass_positive:IsPurgeException() return false end
function modifier_item_greater_cuirass_positive:RemoveOnDeath() return true end
function modifier_item_greater_cuirass_positive:IsHidden() return false end

function modifier_item_greater_cuirass_positive:OnCreated(data)
    local ability = self:GetAbility() 
    self.aura_positive_armor = ability:GetSpecialValueFor("aura_positive_armor")
    self.aura_attack_speed = ability:GetSpecialValueFor("aura_attack_speed")
    self.aura_radius = ability:GetCastRange(Vector(), nil)
    if not IsServer() then return end
    self:OnIntervalThink()
    self:StartIntervalThink(FrameTime())
end

function modifier_item_greater_cuirass_positive:OnIntervalThink()
    local stacks = 0
    local parent = self:GetParent()
    local units = FindUnitsInRadius(parent:GetTeamNumber(), parent:GetAbsOrigin(), nil, self.aura_radius, DOTA_UNIT_TARGET_TEAM_FRIENDLY, 1, 0, 0, false)
    for _, unit in pairs(units) do
        stacks = stacks + unit:GetCountItemsInInventoryAndBackpack(nil, "item_greater_cuirass")
    end
    self:SetStackCount(stacks)
end

function modifier_item_greater_cuirass_positive:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_item_greater_cuirass_positive:GetModifierPhysicalArmorBonus()
    return self.aura_positive_armor*self:GetStackCount()
end

function modifier_item_greater_cuirass_positive:GetModifierAttackSpeedBonus_Constant()
    return self.aura_attack_speed*self:GetStackCount()
end