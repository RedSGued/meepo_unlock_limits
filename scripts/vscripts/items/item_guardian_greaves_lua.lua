item_guardian_greaves_lua = class({})

function item_guardian_greaves_lua:OnSpellStart()
	local manaReplenishAmount = self:GetSpecialValueFor("replenish_mana")
	local healAmount = self:GetSpecialValueFor("replenish_health")
	self:GetCaster():Purge(false, true, false, false, false)

	local particleCast = ParticleManager:CreateParticle("particles/items3_fx/warmage.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
	ParticleManager:ReleaseParticleIndex(particleCast)
	self:GetCaster():EmitSound("Item.GuardianGreaves.Activate")

	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetSpecialValueFor("replenish_radius"), DOTA_UNIT_TARGET_TEAM_FRIENDLY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
	for _, hero in pairs(units) do
		SendOverheadEventMessage(hero:GetPlayerOwner(), OVERHEAD_ALERT_HEAL, hero, healAmount, self:GetCaster():GetPlayerOwner())
		hero:Heal(healAmount, self)
		if hero:IsHero() then
			local particleHeal = ParticleManager:CreateParticle("particles/items3_fx/warmage_recipient.vpcf", PATTACH_ABSORIGIN_FOLLOW, hero)
			ParticleManager:ReleaseParticleIndex(particleHeal)
		else
			local particleHealNonHero = ParticleManager:CreateParticle("particles/items3_fx/warmage_recipient_nonhero.vpcf", PATTACH_ABSORIGIN_FOLLOW, hero)
			ParticleManager:ReleaseParticleIndex(particleHealNonHero)
		end

		SendOverheadEventMessage(hero:GetPlayerOwner(), OVERHEAD_ALERT_MANA_ADD, hero, manaReplenishAmount, self:GetCaster():GetPlayerOwner())
		hero:GiveMana(manaReplenishAmount)
	end
end

function item_guardian_greaves_lua:GetIntrinsicModifierName()
	return "modifier_item_guardian_greaves_lua"
end

modifier_item_guardian_greaves_lua = class({})

LinkLuaModifier("modifier_item_guardian_greaves_lua", "items/item_guardian_greaves_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_guardian_greaves_aura_lua", "items/item_guardian_greaves_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_guardian_greaves_lua:IsHidden()
	return true
end

function modifier_item_guardian_greaves_lua:IsDebuff()
	return false
end

function modifier_item_guardian_greaves_lua:IsPurgable()
	return false
end

function modifier_item_guardian_greaves_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_guardian_greaves_lua:IsStunDebuff()
	return false
end

function modifier_item_guardian_greaves_lua:RemoveOnDeath()
	return false
end

function modifier_item_guardian_greaves_lua:DestroyOnExpire()
	return false
end

function modifier_item_guardian_greaves_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_guardian_greaves_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
	}
end

function modifier_item_guardian_greaves_lua:GetModifierMoveSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("bonus_movement")
end

function modifier_item_guardian_greaves_lua:GetModifierConstantManaRegen()
	return self:GetAbility():GetSpecialValueFor("mana_regen")
end

function modifier_item_guardian_greaves_lua:GetModifierPhysicalArmorBonus()
	return self:GetAbility():GetSpecialValueFor("bonus_armor")
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_item_guardian_greaves_lua:IsAura()
	return not self:GetParent():IsIllusion()
end

function modifier_item_guardian_greaves_lua:GetModifierAura()
	return "modifier_item_guardian_greaves_aura_lua"
end

function modifier_item_guardian_greaves_lua:GetAuraRadius()
	return self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_item_guardian_greaves_lua:GetAuraDuration()
	return 0.5
end

function modifier_item_guardian_greaves_lua:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_item_guardian_greaves_lua:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_item_guardian_greaves_lua:GetAuraSearchFlags()
	return 0
end

modifier_item_guardian_greaves_aura_lua = class({})
--Classifications template
function modifier_item_guardian_greaves_aura_lua:IsHidden()
	return false
end

function modifier_item_guardian_greaves_aura_lua:IsDebuff()
	return false
end

function modifier_item_guardian_greaves_aura_lua:IsPurgable()
	return false
end

function modifier_item_guardian_greaves_aura_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_guardian_greaves_aura_lua:IsStunDebuff()
	return false
end

function modifier_item_guardian_greaves_aura_lua:RemoveOnDeath()
	return true
end

function modifier_item_guardian_greaves_aura_lua:DestroyOnExpire()
	return true
end

function modifier_item_guardian_greaves_aura_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_guardian_greaves_aura_lua:OnCreated()
    if not IsServer() then
        return
    end
    self:OnIntervalThink()
    self:StartIntervalThink(FrameTime())
end

function modifier_item_guardian_greaves_aura_lua:OnIntervalThink()
    local c = self:GetCaster():GetCountItemsInInventoryAndBackpack(self:GetAbility())
    if c > 1 then
        self:SetStackCount(c)
    else
        self:SetStackCount(0)
    end
end

function modifier_item_guardian_greaves_aura_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
	}
end

function modifier_item_guardian_greaves_aura_lua:GetModifierPhysicalArmorBonus()
	if self:GetParent():IsHero() and self:GetParent():GetHealthPercent() < self:GetAbility():GetSpecialValueFor("aura_bonus_threshold") then
		return self:GetAbility():GetSpecialValueFor("aura_armor_bonus") * math.max(self:GetStackCount(), 1)
	end
	return self:GetAbility():GetSpecialValueFor("aura_armor") * math.max(self:GetStackCount(), 1)
end

function modifier_item_guardian_greaves_aura_lua:GetModifierConstantHealthRegen()
	if self:GetParent():IsHero() and self:GetParent():GetHealthPercent() < self:GetAbility():GetSpecialValueFor("aura_bonus_threshold") then
		return self:GetAbility():GetSpecialValueFor("aura_health_regen_bonus") * math.max(self:GetStackCount(), 1)
	end
	return self:GetAbility():GetSpecialValueFor("aura_health_regen") * math.max(self:GetStackCount(), 1)
end

function modifier_item_guardian_greaves_aura_lua:GetModifierConstantManaRegen()
	if self:GetParent():IsHero() and self:GetParent():GetHealthPercent() < self:GetAbility():GetSpecialValueFor("aura_bonus_threshold") then
		return self:GetAbility():GetSpecialValueFor("aura_mana_regen_bonus") * math.max(self:GetStackCount(), 1)
	end
	return self:GetAbility():GetSpecialValueFor("aura_mana_regen") * math.max(self:GetStackCount(), 1)
end