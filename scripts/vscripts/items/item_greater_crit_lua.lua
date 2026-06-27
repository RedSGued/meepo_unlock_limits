item_greater_crit_lua = class({})

function item_greater_crit_lua:GetIntrinsicModifierName()
	return "modifier_item_greater_crit_lua"
end

modifier_item_greater_crit_lua = class({})

LinkLuaModifier("modifier_item_greater_crit_lua", "items/item_greater_crit_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_greater_crit_lua:IsHidden()
	return true
end

function modifier_item_greater_crit_lua:IsDebuff()
	return false
end

function modifier_item_greater_crit_lua:IsPurgable()
	return false
end

function modifier_item_greater_crit_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_greater_crit_lua:IsStunDebuff()
	return false
end

function modifier_item_greater_crit_lua:RemoveOnDeath()
	return false
end

function modifier_item_greater_crit_lua:DestroyOnExpire()
	return false
end

function modifier_item_greater_crit_lua:OnCreated()
	if not IsServer() then
		return
	end
	self:StartIntervalThink(FrameTime())
end

function modifier_item_greater_crit_lua:OnIntervalThink()
	self:SetStackCount(self:GetParent():GetCountItemsInInventoryAndBackpack(self:GetAbility()))
end

function modifier_item_greater_crit_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE
	}
end

function modifier_item_greater_crit_lua:GetModifierPreAttack_CriticalStrike(keys)
	if (keys.target and not keys.target:IsOther() and not keys.target:IsBuilding() and keys.target:GetTeamNumber() ~= self:GetParent():GetTeamNumber()) and RollPseudoRandomPercentage(self:GetAbility():GetSpecialValueFor("crit_chance"), DOTA_PSEUDO_RANDOM_ITEM_GREATERCRIT, self:GetParent()) then
		return self:GetAbility():GetSpecialValueFor("crit_multiplier")
	end
end

function modifier_item_greater_crit_lua:GetModifierPreAttack_BonusDamage()
	return self:GetAbility():GetSpecialValueFor("bonus_damage")
end