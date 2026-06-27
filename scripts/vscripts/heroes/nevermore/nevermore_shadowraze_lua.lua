LinkLuaModifier("modifier_nevermore_shadowraze_lua_debuff", "heroes/nevermore/nevermore_shadowraze_lua", LUA_MODIFIER_MOTION_NONE)

nevermore_shadowraze1_lua = class({})
nevermore_shadowraze2_lua = nevermore_shadowraze1_lua
nevermore_shadowraze3_lua = nevermore_shadowraze1_lua

function nevermore_shadowraze1_lua:Precache(context)
    PrecacheResource( "particle", "particles/units/heroes/hero_nevermore/nevermore_shadowraze.vpcf", context )
end

function nevermore_shadowraze1_lua:GetAOERadius()
	if self:bIsUpgraded() then
		return self:GetSpecialValueFor("shadowraze_radius")
	end
	return 0
end

function nevermore_shadowraze1_lua:GetBehavior()
	if self:bIsUpgraded() then
		return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_AOE
	end
	return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_IGNORE_BACKSWING
end

function nevermore_shadowraze1_lua:GetCastRange(vLocation, hTarget)
	if self:bIsUpgraded() then
		return 900
	end
	return self:GetSpecialValueFor("shadowraze_range") - self:GetCaster():GetCastRangeBonus()
end

function nevermore_shadowraze1_lua:OnSpellStart()
	local raze_radius = self:GetSpecialValueFor("shadowraze_radius")
	local raze_distance = self:GetSpecialValueFor("shadowraze_range")
	local raze_point = self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector() * raze_distance
	if self:bIsUpgraded() then
		raze_point = self:GetCursorPosition()
	end
	CastShadowRazeOnPoint(self:GetCaster(), self, raze_point, raze_radius)
	self:GetCaster():EmitSound("Hero_Nevermore.Shadowraze")
end

function CastShadowRazeOnPoint(caster, ability, point, radius)

	local particle_raze_fx = ParticleManager:CreateParticle("particles/units/heroes/hero_nevermore/nevermore_shadowraze.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(particle_raze_fx, 0, point)
	ParticleManager:SetParticleControl(particle_raze_fx, 1, Vector(radius, 1, 1))
	ParticleManager:ReleaseParticleIndex(particle_raze_fx)

	local enemies = FindUnitsInRadius(caster:GetTeamNumber(), point, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)

	if caster:HasShard() then
		local heroes = FindUnitsInRadius(caster:GetTeamNumber(), point, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		ability:EndCooldown()
		local reduction = ability:GetEffectiveCooldown(ability:GetLevel()) - #heroes * ability:GetSpecialValueFor("cooldown_reduction_on_hero_hit")
		ability:StartCooldown(max(reduction, 0))
	end

	for _,enemy in pairs(enemies) do
		if not enemy:IsMagicImmune()  then
			ApplyShadowRazeDamage(caster, ability, enemy)
		end
	end

end

function ApplyShadowRazeDamage(caster, ability, enemy)
	local damage = ability:GetSpecialValueFor("shadowraze_damage")
	local stack_bonus_damage = ability:GetSpecialValueFor("stack_bonus_damage")

	local duration = ability:GetSpecialValueFor("duration")

	local modifier = enemy:FindModifierByName("modifier_nevermore_shadowraze_lua_debuff")

	if modifier then
		damage = damage + ( stack_bonus_damage * modifier:GetStackCount() )
	end

	if ability:GetSpecialValueFor("procs_attack") > 0 then
		caster:PerformAttack(enemy, true, true, true, false, false, false, true)
	end

	ApplyDamage({victim = enemy, damage = damage, damage_type = DAMAGE_TYPE_MAGICAL, attacker = caster, ability = ability})    
	enemy:AddNewModifier(caster, ability, "modifier_nevermore_shadowraze_lua_debuff", {duration = duration})
end

modifier_nevermore_shadowraze_lua_debuff = class ({})

function modifier_nevermore_shadowraze_lua_debuff:IsDebuff() return true end
function modifier_nevermore_shadowraze_lua_debuff:IsPurgable() return true end

function modifier_nevermore_shadowraze_lua_debuff:OnCreated()
	self.movement_speed_pct = self:GetAbility():GetSpecialValueFor("movement_speed_pct")
	self.stack_bonus_damage = self:GetAbility():GetSpecialValueFor("stack_bonus_damage")
	if not IsServer() then return end
	self:SetStackCount(1)
end

function modifier_nevermore_shadowraze_lua_debuff:OnRefresh()
	if not IsServer() then return end
	self:IncrementStackCount()
end

function modifier_nevermore_shadowraze_lua_debuff:DeclareFunctions()
	return 
	{
		MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end

function modifier_nevermore_shadowraze_lua_debuff:OnTooltip()
	return self:GetStackCount() * self.stack_bonus_damage
end

function modifier_nevermore_shadowraze_lua_debuff:GetModifierMoveSpeedBonus_Percentage()
	return self.movement_speed_pct * self:GetStackCount()
end

function modifier_nevermore_shadowraze_lua_debuff:GetEffectName()
	return "particles/units/heroes/hero_nevermore/nevermore_shadowraze_debuff.vpcf"
end