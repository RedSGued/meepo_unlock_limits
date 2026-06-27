item_quelling_blade_lua = class({})

function item_quelling_blade_lua:GetIntrinsicModifierName()
	return "modifier_item_quelling_blade_lua"
end

function item_quelling_blade_lua:OnSpellStart()
	local target = self:GetCursorTarget()
	if target and target.CutDown then
		target:CutDown(self:GetCaster():GetTeamNumber())
	else
        GridNav:DestroyTreesAroundPoint(target:GetAbsOrigin(), 10, true)
	end
end

modifier_item_quelling_blade_lua = class({})

LinkLuaModifier("modifier_item_quelling_blade_lua", "items/item_quelling_blade_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_quelling_blade_lua:IsHidden()
	return true
end

function modifier_item_quelling_blade_lua:IsDebuff()
	return false
end

function modifier_item_quelling_blade_lua:IsPurgable()
	return false
end

function modifier_item_quelling_blade_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_quelling_blade_lua:IsStunDebuff()
	return false
end

function modifier_item_quelling_blade_lua:RemoveOnDeath()
	return false
end

function modifier_item_quelling_blade_lua:DestroyOnExpire()
	return false
end

function modifier_item_quelling_blade_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_quelling_blade_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL
	}
end

function modifier_item_quelling_blade_lua:GetModifierProcAttack_BonusDamage_Physical(data)
	if data.target:IsCreep() then
		if data.attacker:IsRangedAttacker() then
			return self:GetAbility():GetSpecialValueFor("damage_bonus_ranged")
		else
			return self:GetAbility():GetSpecialValueFor("damage_bonus")
		end
	end
end

