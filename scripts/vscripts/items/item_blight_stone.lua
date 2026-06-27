LinkLuaModifier( "modifier_item_blight_stone", "items/item_blight_stone.lua", LUA_MODIFIER_MOTION_NONE )
--Abilities
if item_blight_stone == nil then
	item_blight_stone = class({})
end
function item_blight_stone:GetIntrinsicModifierName()
	return "modifier_item_blight_stone"
end
---------------------------------------------------------------------
--Modifiers
if modifier_item_blight_stone == nil then
	modifier_item_blight_stone = class({})
end
function modifier_item_blight_stone:OnCreated(params)
	if IsServer() then
	end
end
function modifier_item_blight_stone:OnRefresh(params)
	if IsServer() then
	end
end
function modifier_item_blight_stone:OnDestroy()
	if IsServer() then
	end
end
function modifier_item_blight_stone:DeclareFunctions()
	return {
	}
end