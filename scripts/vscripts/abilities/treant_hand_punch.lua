LinkLuaModifier( "modifier_treant_hand_punch", "abilities/treant_hand_punch.lua", LUA_MODIFIER_MOTION_NONE )
--Abilities
if treant_hand_punch == nil then
	treant_hand_punch = class({})
end
function treant_hand_punch:GetIntrinsicModifierName()
	return "modifier_treant_hand_punch"
end
---------------------------------------------------------------------
--Modifiers
if modifier_treant_hand_punch == nil then
	modifier_treant_hand_punch = class({})
end
function modifier_treant_hand_punch:OnCreated(params)
	if IsServer() then
	end
end
function modifier_treant_hand_punch:OnRefresh(params)
	if IsServer() then
	end
end
function modifier_treant_hand_punch:OnDestroy()
	if IsServer() then
	end
end
function modifier_treant_hand_punch:DeclareFunctions()
	return {
	}
end