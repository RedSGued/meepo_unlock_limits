LinkLuaModifier( "modifier_bounty_hunter_shuriken_toss_lua_dummy", "heroes/bounty_hunter/bounty_hunter_shuriken_toss_lua", LUA_MODIFIER_MOTION_NONE )

abaddon_death_coil_lua = class({})

function abaddon_death_coil_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "abaddon_death_coil_30lvl"
    end
    return "abaddon_death_coil"
end

function abaddon_death_coil_lua:GetBehavior()
	local behavior
	if self:bIsUpgraded() then
		behavior = DOTA_ABILITY_BEHAVIOR_UNIT_TARGET + DOTA_ABILITY_BEHAVIOR_POINT
	else
		behavior = DOTA_ABILITY_BEHAVIOR_UNIT_TARGET
	end
	if self:GetSpecialValueFor("effect_radius") > 0 then
		behavior = behavior + DOTA_ABILITY_BEHAVIOR_AOE
	end
	return behavior
end

function abaddon_death_coil_lua:CastFilterResultTarget(target)
	if target == self:GetCaster() then
		return UF_FAIL_CUSTOM
	else
		return UnitFilter(target, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, target:GetTeamNumber())
	end
end

function abaddon_death_coil_lua:GetAOERadius()
	return self:GetSpecialValueFor("effect_radius")
end

function abaddon_death_coil_lua:GetCustomCastErrorTarget(target)
	return "#dota_hud_error_cant_cast_on_self"
end

function abaddon_death_coil_lua:OnSpellStart()
	local effect_radius = self:GetSpecialValueFor("effect_radius")
	self:GetCaster():EmitSound("Hero_Abaddon.DeathCoil.Cast")
	local target = self:GetCursorTarget()
	if target == nil then
		local point = self:GetCursorPosition()
		target = CreateUnitByName("npc_dota_companion", point, false, nil, nil, self:GetCaster():GetTeamNumber())
		target:AddNewModifier(self, nil, "modifier_bounty_hunter_shuriken_toss_lua_dummy", {})
	end
	if effect_radius > 0 then
		local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCursorPosition(), nil, effect_radius, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _,unit in pairs(units) do
			if unit ~= target then
				self:FireCoil(unit)
			end
		end
	end
	self:FireCoil(target, true)
end

function abaddon_death_coil_lua:FireCoil(target, main)
	if main then
		local damage
		if target:GetTeam() ~= self:GetCaster():GetTeam() then
			damage = self:GetSpecialValueFor("self_damage_enemy_target") / 100 * self:GetSpecialValueFor("target_damage")
		else
			damage = self:GetSpecialValueFor("self_damage") / 100 * self:GetSpecialValueFor("heal_amount")
		end
		ApplyDamage({
			victim = self:GetCaster(),
			attacker = self:GetCaster(),
			ability = self,
			damage = damage,
			damage_type = DAMAGE_TYPE_PURE,
			damage_flags = DOTA_DAMAGE_FLAG_NON_LETHAL
		})
	end

	local projectile = {
		Target = target,
		Source = self:GetCaster(),
		Ability = self,
		EffectName = "particles/units/heroes/hero_abaddon/abaddon_death_coil.vpcf",
		bDodgeable = false,
		bProvidesVision = false,
		iMoveSpeed = self:GetSpecialValueFor( "missile_speed" ),
		iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION,
		ExtraData = {main = main}
	}
	ProjectileManager:CreateTrackingProjectile(projectile)
end

function abaddon_death_coil_lua:OnProjectileHit_ExtraData(target, vLocation, ExtraData)
	if target then
		local caster = self:GetCaster()
		target:EmitSound("Hero_Abaddon.DeathCoil.Target")
		
		local damage = self:GetSpecialValueFor( "target_damage")
		local heal = self:GetSpecialValueFor( "heal_amount" )

		if target:GetTeamNumber() ~= caster:GetTeamNumber() then
			if not target:TriggerSpellAbsorb(self) then
				ApplyDamage({ victim = target, attacker = caster, damage = damage,	damage_type = DAMAGE_TYPE_MAGICAL, ability = self})
				if self:GetSpecialValueFor("perform_attack") == 1 then
					caster:PerformAttack(target, true, true, true, false, false, true, true)
					local damage_attack = caster:GetAverageTrueAttackDamage(target) * self:GetSpecialValueFor("damage_percentage_on_perform_attack") / 100
					ApplyDamage({ victim = target, attacker = caster, damage = damage_attack, damage_type = DAMAGE_TYPE_PHYSICAL, ability = self})
				end
			end
		else
			local healAmount = self:GetSpecialValueFor( "heal_amount" )
			target:HealWithParams(healAmount, self, false, true, caster, false)
			SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, target, healAmount, caster:GetPlayerOwner())
		end

		if self:bIsUpgraded() and ExtraData.main and not target:IsHero() then
			FindClearSpaceForUnit(caster, vLocation, true)
		end

		if target:GetUnitName() == "npc_dota_companion" then
			UTIL_Remove(target)
		end
	end
end