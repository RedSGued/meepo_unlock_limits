item_remote_mine_control_lua = class({})

function item_remote_mine_control_lua:OnSpellStart()
	local ent = Entities:FindAllByClassname("npc_dota_techies_mines")
	for _,unit in pairs(ent) do
		local mod = unit:FindModifierByName("modifier_techies_land_mines_lua")
		if mod then
			mod:Explosion(true)
		end
	end
end