LinkLuaModifier( "modifier_item_mekansm_lua", "items/item_mekansm_lua", LUA_MODIFIER_MOTION_NONE )	
LinkLuaModifier( "modifier_item_mekansm_aura_lua", "items/item_mekansm_lua", LUA_MODIFIER_MOTION_NONE )	

item_mekansm_lua = class({})

function item_mekansm_lua:GetIntrinsicModifierName()
	return "modifier_item_mekansm_lua"
end

function item_mekansm_lua:OnSpellStart()
	local heal_amount = self:GetSpecialValueFor("heal_amount")
	self:GetCaster():EmitSound("DOTA_Item.Mekansm.Activate")
	local particle_1 = ParticleManager:CreateParticle("particles/items2_fx/mekanism.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
	ParticleManager:ReleaseParticleIndex(particle_1)

	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetSpecialValueFor("heal_radius"), DOTA_UNIT_TARGET_TEAM_FRIENDLY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)

	for _, unit in pairs(units) do
		unit:Heal(heal_amount, self)
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, unit, heal_amount, nil)
		unit:EmitSound("DOTA_Item.Mekansm.Target")
		local particle_2 = ParticleManager:CreateParticle("particles/items2_fx/mekanism_recipient.vpcf", PATTACH_ABSORIGIN_FOLLOW, unit)
		ParticleManager:SetParticleControl(particle_2, 0, self:GetCaster():GetAbsOrigin())
		ParticleManager:SetParticleControl(particle_2, 1, unit:GetAbsOrigin())
		ParticleManager:ReleaseParticleIndex(particle_2)
	end
end

modifier_item_mekansm_lua = class({})

function modifier_item_mekansm_lua:IsHidden() return true end
function modifier_item_mekansm_lua:IsPurgable()	return false end
function modifier_item_mekansm_lua:RemoveOnDeath()	return false end
function modifier_item_mekansm_lua:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_mekansm_lua:DeclareFunctions()
	return{

		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
	}
end

function modifier_item_mekansm_lua:GetModifierPhysicalArmorBonus()
	return self:GetAbility():GetSpecialValueFor("bonus_armor")
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_item_mekansm_lua:IsAura()
	return not self:GetParent():IsIllusion()
end

function modifier_item_mekansm_lua:GetModifierAura()
	return "modifier_item_mekansm_aura_lua"
end

function modifier_item_mekansm_lua:GetAuraRadius()
	return self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_item_mekansm_lua:GetAuraDuration()
	return 0.5
end

function modifier_item_mekansm_lua:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_item_mekansm_lua:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_item_mekansm_lua:GetAuraSearchFlags()
	return 0
end

modifier_item_mekansm_aura_lua = class({})
--Classifications template
function modifier_item_mekansm_aura_lua:IsHidden()
    return false
end

function modifier_item_mekansm_aura_lua:IsDebuff()
    return false
end

function modifier_item_mekansm_aura_lua:IsPurgable()
    return false
end

function modifier_item_mekansm_aura_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_mekansm_aura_lua:IsStunDebuff()
    return false
end

function modifier_item_mekansm_aura_lua:RemoveOnDeath()
    return true
end

function modifier_item_mekansm_aura_lua:DestroyOnExpire()
    return true
end

function modifier_item_mekansm_aura_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_mekansm_aura_lua:OnCreated()
    if not IsServer() then
        return
    end
	
    self:OnIntervalThink()
    self:StartIntervalThink(FrameTime())
end

function modifier_item_mekansm_aura_lua:OnIntervalThink()
    local c = self:GetCaster():GetCountItemsInInventoryAndBackpack(self:GetAbility())
    if c > 1 then
        self:SetStackCount(c)
    else
        self:SetStackCount(0)
    end
end

function modifier_item_mekansm_aura_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT
    }
end

function modifier_item_mekansm_aura_lua:GetModifierConstantHealthRegen()
    return self:GetAbility():GetSpecialValueFor("aura_health_regen") * math.max(self:GetStackCount(), 1)
end