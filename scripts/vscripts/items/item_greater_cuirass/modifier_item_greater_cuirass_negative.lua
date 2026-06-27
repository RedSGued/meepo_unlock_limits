LinkLuaModifier("modifier_item_greater_cuirass_negative", "items/item_greater_cuirass/modifier_item_greater_cuirass_negative", 0)

modifier_item_greater_cuirass_negative_aura = modifier_item_greater_cuirass_negative_aura or class({})
function modifier_item_greater_cuirass_negative_aura:IsPurgable() return false end
function modifier_item_greater_cuirass_negative_aura:IsPurgeException() return false end
function modifier_item_greater_cuirass_negative_aura:RemoveOnDeath() return false end
function modifier_item_greater_cuirass_negative_aura:IsHidden() return true end

function modifier_item_greater_cuirass_negative_aura:OnCreated()
    local ability = self:GetAbility() 
    self.aura_radius = ability:GetCastRange(Vector(), nil)
end

function modifier_item_greater_cuirass_negative_aura:IsAura(data)
    return true
end

function modifier_item_greater_cuirass_negative_aura:IsAuraActiveOnDeath(data)
    return false
end

function modifier_item_greater_cuirass_negative_aura:GetAuraDuration()
    return 0.5
end

function modifier_item_greater_cuirass_negative_aura:GetAuraRadius()
    return self.aura_radius
end

function modifier_item_greater_cuirass_negative_aura:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_NONE 
end

function modifier_item_greater_cuirass_negative_aura:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_item_greater_cuirass_negative_aura:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HEROES_AND_CREEPS + DOTA_UNIT_TARGET_BUILDING
end

function modifier_item_greater_cuirass_negative_aura:GetAuraEntityReject(hEntity)
    return false
end

function modifier_item_greater_cuirass_negative_aura:GetModifierAura()
    return "modifier_item_greater_cuirass_negative"
end

modifier_item_greater_cuirass_negative = modifier_item_greater_cuirass_negative or class({})
function modifier_item_greater_cuirass_negative:IsPurgable() return false end
function modifier_item_greater_cuirass_negative:IsPurgeException() return false end
function modifier_item_greater_cuirass_negative:RemoveOnDeath() return true end
function modifier_item_greater_cuirass_negative:IsHidden() return false end


function modifier_item_greater_cuirass_negative:OnCreated(data)
    local ability = self:GetAbility() 
    self.aura_negative_armor = ability:GetSpecialValueFor("aura_negative_armor")
    self.aura_radius = ability:GetCastRange(Vector(), nil)
    if not IsServer() then return end
    self:OnIntervalThink()
    self:StartIntervalThink(FrameTime())
end

function modifier_item_greater_cuirass_negative:OnIntervalThink()
    local stacks = 0
    local parent = self:GetParent()
    local units = FindUnitsInRadius(parent:GetTeamNumber(), parent:GetAbsOrigin(), nil, self.aura_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, 1, 0, 0, false)
    for _, unit in pairs(units) do
        stacks = stacks + unit:GetCountItemsInInventoryAndBackpack(nil, "item_greater_cuirass")
    end
    self:SetStackCount(stacks)
end

function modifier_item_greater_cuirass_negative:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
    }
end

function modifier_item_greater_cuirass_negative:GetModifierPhysicalArmorBonus()
    return self.aura_negative_armor*self:GetStackCount()
end