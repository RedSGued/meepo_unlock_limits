LinkLuaModifier("modifier_undying_decay_buff_lua", "heroes/undying/undying_decay_lua/modifier_undying_decay_buff_lua", 0)
LinkLuaModifier("modifier_undying_decay_debuff_lua", "heroes/undying/undying_decay_lua/modifier_undying_decay_debuff_lua", 0)
LinkLuaModifier("modifier_tombstone_passive", "heroes/undying/undying_tombstone_passive/modifier_tombstone_passive", 0)

undying_decay_lua = undying_decay_lua or class({})

function undying_decay_lua:OnAbilityUpgrade(hAbility)
    local ability_name = hAbility:GetAbilityName()
    local ability_level = hAbility:GetLevel()
	local ability_upgrade_level = hAbility:GetUpgradeLevel()
    local caster = self:GetCaster()
    if ability_name == "undying_flesh_golem" and ability_level == ability_upgrade_level then
        local ability = caster:AddAbility("undying_flesh_golem_lua")
        ability:SetLevel(ability_level)
        if caster:HasModifier("modifier_undying_flesh_golem") then
            ability:StartCooldown(caster:FindModifierByName("modifier_undying_flesh_golem"):GetRemainingTime())
        end
        caster:SwapAbilities("undying_flesh_golem", "undying_flesh_golem_lua", false, true)
    end
	if ability_name == "undying_tombstone" and ability_level == ability_upgrade_level then
        local ability = caster:AddAbility("undying_tombstone_lua")
		ability:SetLevel(ability_level)
		ability:StartCooldown(hAbility:GetCooldownTimeRemaining())
		caster:SwapAbilities("undying_tombstone", "undying_tombstone_lua", false, true)
		caster:AddNewModifier_safe(caster, ability, "modifier_tombstone_passive", {})
    end
	if ability_name == "undying_soul_rip" and ability_level == ability_upgrade_level then
        local ability = caster:AddAbility("undying_arms")
		ability:SetLevel(ability_level)
		ability:StartCooldown(hAbility:GetCooldownTimeRemaining())
		caster:SwapAbilities("undying_soul_rip", "undying_arms", false, true)
		-- caster:AddNewModifier(caster, hAbility, "modifier_tombstone_passive", {})
    end
end

function undying_decay_lua:GetAbilityTextureName()
	return self:bIsUpgraded() and "undying_decay_30lvl" or "undying_decay"
end

function undying_decay_lua:OnSpellStart()
	if not IsServer() then return end
	local caster = self:GetCaster()
	local cursor_position = self:GetCursorPosition()
	local radius = self:GetSpecialValueFor("radius")
	local target_flags = self:GetAbilityTargetType()
	local damage_type = self:GetAbilityDamageType()
	local damage = self:GetSpecialValueFor("decay_damage")
	local creep_damage_multiplier = self:GetSpecialValueFor("creep_damage_multiplier")
	EmitSoundOnLocationWithCaster(cursor_position, "Hero_Undying.Decay.Cast", self:GetCaster())
	local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_undying/undying_decay.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(particle, 0, cursor_position)
	ParticleManager:SetParticleControl(particle, 1, Vector(radius, radius, radius))
    ParticleManager:SetParticleControl(particle, 2, self:GetCaster():GetAbsOrigin())
	ParticleManager:ReleaseParticleIndex(particle)

	local units = FindUnitsInRadius(caster:GetTeamNumber(), cursor_position, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, target_flags, DOTA_UNIT_TARGET_FLAG_NONE, 0, false)
	for _, unit in ipairs(units) do
		local damage_table = {
			victim = unit,
			attacker = caster,
			damage = damage * (unit:IsCreep() and creep_damage_multiplier or 1),
			damage_type = damage_type,
			ability = self
		}
		ApplyDamage(damage_table)
		if unit:IsRealHero() then
            local strength_transfer_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_undying/undying_decay_strength_xfer.vpcf", PATTACH_ABSORIGIN_FOLLOW, unit)
            ParticleManager:SetParticleControlEnt(strength_transfer_particle, 0, unit, PATTACH_POINT_FOLLOW, "attach_hitloc", unit:GetAbsOrigin(), true)
            ParticleManager:SetParticleControlEnt(strength_transfer_particle, 1, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
            ParticleManager:ReleaseParticleIndex(strength_transfer_particle)

			unit:EmitSound("Hero_Undying.Decay.Target")
            caster:EmitSound("Hero_Undying.Decay.Transfer")
			unit:AddNewModifier(caster, self, "modifier_undying_decay_debuff_lua", {duration = self:GetSpecialValueFor("decay_duration")})
			caster:AddNewModifier(caster, self, "modifier_undying_decay_buff_lua", {duration = self:GetSpecialValueFor("decay_duration")})
		end
	end
end

function undying_decay_lua:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end