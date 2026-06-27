item_arcane_boots_lua = class({})

function item_arcane_boots_lua:GetIntrinsicModifierName()
    return "modifier_item_arcane_boots_lua"
end

function item_arcane_boots_lua:OnSpellStart()
	local replenish_amount = self:GetSpecialValueFor("replenish_amount")
	self:GetCaster():EmitSound("DOTA_Item.ArcaneBoots.Activate")
	local particle_1 = ParticleManager:CreateParticle("particles/items_fx/arcane_boots.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
	ParticleManager:ReleaseParticleIndex(particle_1)
	
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetSpecialValueFor("replenish_radius"), DOTA_UNIT_TARGET_TEAM_FRIENDLY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)

	for _, unit in pairs(units) do
        local particle_2 = ParticleManager:CreateParticle("particles/items_fx/arcane_boots_recipient.vpcf", PATTACH_ABSORIGIN_FOLLOW, unit)
        ParticleManager:ReleaseParticleIndex(particle_2)
        unit:GiveMana(replenish_amount)
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_MANA_ADD , unit, replenish_amount, nil)
    end
end

modifier_item_arcane_boots_lua = class({})

LinkLuaModifier("modifier_item_arcane_boots_lua", "items/item_arcane_boots_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_arcane_boots_lua_aura_effect", "items/item_arcane_boots_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_arcane_boots_lua:IsHidden()
    return true
end

function modifier_item_arcane_boots_lua:IsDebuff()
    return false
end

function modifier_item_arcane_boots_lua:IsPurgable()
    return false
end

function modifier_item_arcane_boots_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_arcane_boots_lua:IsStunDebuff()
    return false
end

function modifier_item_arcane_boots_lua:RemoveOnDeath()
    return false
end

function modifier_item_arcane_boots_lua:DestroyOnExpire()
    return false
end

function modifier_item_arcane_boots_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_arcane_boots_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
    }
end

function modifier_item_arcane_boots_lua:GetModifierMoveSpeedBonus_Constant()
    return self:GetAbility():GetSpecialValueFor("bonus_movement")
end

function modifier_item_arcane_boots_lua:GetModifierConstantManaRegen()
    return self:GetAbility():GetSpecialValueFor("mana_regen")
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_item_arcane_boots_lua:IsAura()
    return not self:GetParent():IsIllusion()
end

function modifier_item_arcane_boots_lua:GetModifierAura()
    return "modifier_item_arcane_boots_lua_aura_effect"
end

function modifier_item_arcane_boots_lua:GetAuraRadius()
    return self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_item_arcane_boots_lua:GetAuraDuration()
    return 0.5
end

function modifier_item_arcane_boots_lua:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_item_arcane_boots_lua:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_item_arcane_boots_lua:GetAuraSearchFlags()
    return 0
end

modifier_item_arcane_boots_lua_aura_effect = class({})
--Classifications template
function modifier_item_arcane_boots_lua_aura_effect:IsHidden()
    return false
end

function modifier_item_arcane_boots_lua_aura_effect:IsDebuff()
    return false
end

function modifier_item_arcane_boots_lua_aura_effect:IsPurgable()
    return false
end

function modifier_item_arcane_boots_lua_aura_effect:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_arcane_boots_lua_aura_effect:IsStunDebuff()
    return false
end

function modifier_item_arcane_boots_lua_aura_effect:RemoveOnDeath()
    return true
end

function modifier_item_arcane_boots_lua_aura_effect:DestroyOnExpire()
    return true
end

function modifier_item_arcane_boots_lua_aura_effect:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_arcane_boots_lua_aura_effect:OnCreated()
    if not IsServer() then
        return
    end
    self:OnIntervalThink()
    self:StartIntervalThink(FrameTime())
end

function modifier_item_arcane_boots_lua_aura_effect:OnIntervalThink()
    local c = self:GetCaster():GetCountItemsInInventoryAndBackpack(self:GetAbility())
    if c > 1 then
        self:SetStackCount(c)
    else
        self:SetStackCount(0)
    end
end

function modifier_item_arcane_boots_lua_aura_effect:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
    }
end

function modifier_item_arcane_boots_lua_aura_effect:GetModifierConstantHealthRegen()
    return self:GetAbility():GetSpecialValueFor("aura_mana_regen") * math.max(self:GetStackCount(), 1)
end