LinkLuaModifier( "modifier_tinker_defense_matrix_30lvl", "heroes/tinker/tinker_defense_matrix_30lvl.lua", LUA_MODIFIER_MOTION_NONE )

tinker_defense_matrix_30lvl = class({})

function tinker_defense_matrix_30lvl:Spawn()
	if not IsServer() then return end
end

function tinker_defense_matrix_30lvl:GetAbilityTextureName()
	return "tinker_defense_matrix_30lvl"
end

function tinker_defense_matrix_30lvl:OnSpellStart()
	local target = self:GetCursorTarget()
	if not target then return end
	
	local caster = self:GetCaster()
	local damage_absorb = self:GetSpecialValueFor("damage_absorb")
	local status_resistance = self:GetSpecialValueFor("status_resistance")
	local barrier_duration = self:GetSpecialValueFor("barrier_duration")
	
	target:AddNewModifier(caster, self, "modifier_tinker_defense_matrix_30lvl", {
		damage_absorb = damage_absorb,
		status_resistance = status_resistance,
		duration = barrier_duration
	})
end