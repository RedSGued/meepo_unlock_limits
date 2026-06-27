LinkLuaModifier( "modifier_bounty_hunter_wind_walk_lua", "heroes/bounty_hunter/bounty_hunter_wind_walk_lua.lua", LUA_MODIFIER_MOTION_NONE )

bounty_hunter_wind_walk_ally_lua = class({})

function bounty_hunter_wind_walk_ally_lua:CastFilterResultTarget( hTarget )
	if self:GetCaster() == hTarget then
		return UF_FAIL_CUSTOM
	end
	return UnitFilter(hTarget, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_NOT_CREEP_HERO, self:GetCaster():GetTeamNumber())
end

function bounty_hunter_wind_walk_ally_lua:GetCustomCastErrorTarget( hTarget )
	if self:GetCaster() == hTarget then
		return "#dota_hud_error_cant_cast_on_self"
	end
end

function bounty_hunter_wind_walk_ally_lua:OnSpellStart()
	local abi = self:GetCaster():FindAbilityByName("bounty_hunter_wind_walk_lua")
	if abi and abi:GetLevel() > 0 then
		self:GetCursorTarget():AddNewModifier(self:GetCaster(), abi, "modifier_bounty_hunter_wind_walk_lua", {duration = abi:GetSpecialValueFor("duration")})
		EmitSoundOn("Hero_BountyHunter.WindWalk", self:GetCursorTarget())
	end
end