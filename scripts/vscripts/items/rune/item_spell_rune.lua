LinkLuaModifier( "modifier_item_spell_rune", "items/rune/item_spell_rune.lua", LUA_MODIFIER_MOTION_NONE )

item_spell_rune = class({})

function item_spell_rune:OnSpellStart()
	local time = math.floor((GameRules:GetDOTATime(false, false) - map_edge.SpellRuneFirstSpawn) / (6 * 60)) + 1
	self:GetCaster():SetAbilityPoints(self:GetCaster():GetAbilityPoints() + time)
    UTIL_Remove(self)
end
