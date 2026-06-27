item_travel_boots_lua = item_travel_boots_lua or class({})
item_travel_boots_lua2 = item_travel_boots_lua or class({})
LinkLuaModifier( "modifier_item_travel_boots_lua", "items/item_travel_boots_lua.lua", LUA_MODIFIER_MOTION_NONE )

function item_travel_boots_lua:GetIntrinsicModifierName()
	return "modifier_item_travel_boots_lua"
end

modifier_item_travel_boots_lua = class({})
function modifier_item_travel_boots_lua:IsHidden() return true end
function modifier_item_travel_boots_lua:IsDebuff() return false end
function modifier_item_travel_boots_lua:IsPurgable() return false end
function modifier_item_travel_boots_lua:IsPurgeException() return false end
function modifier_item_travel_boots_lua:IsStunDebuff() return false end
function modifier_item_travel_boots_lua:RemoveOnDeath() return false end
function modifier_item_travel_boots_lua:DestroyOnExpire() return false end
function modifier_item_travel_boots_lua:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_travel_boots_lua:OnCreated()
	self.bonus_movement_speed = self:GetAbility():GetSpecialValueFor("bonus_movement_speed")
end

function modifier_item_travel_boots_lua:OnRefresh()
	self:OnCreated()
end

function modifier_item_travel_boots_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT
	}
end

function modifier_item_travel_boots_lua:GetModifierMoveSpeedBonus_Constant()
	return self.bonus_movement_speed
end