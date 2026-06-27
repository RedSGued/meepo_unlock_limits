ember_spirit_sleight_of_fist_30lvl = class({})

function ember_spirit_sleight_of_fist_30lvl:GetBehavior()
	if self:GetCaster():HasModifier("modifier_fire_remnant_motion") then
		return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_AOE
	end
	return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_AOE + DOTA_ABILITY_BEHAVIOR_ROOT_DISABLES
end

function ember_spirit_sleight_of_fist_30lvl:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "ember_spirit_sleight_of_fist_30lvl"
	end
	return "ember_spirit_sleight_of_fist"
end

function ember_spirit_sleight_of_fist_30lvl:OnAbilityUpgrade( hAbility )
    if not IsServer() then return end
    if hAbility:GetAbilityName() == "special_bonus_unique_ember_spirit_4" then
        self.BaseClass.OnAbilityUpgrade( self, hAbility )
        self:EnableAbilityChargesOnTalentUpgrade( hAbility, "special_bonus_unique_ember_spirit_4" )
        self:RefreshCharges()
    end
end

function ember_spirit_sleight_of_fist_30lvl:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

function ember_spirit_sleight_of_fist_30lvl:OnSpellStart()
	local ability = self:GetCaster():FindAbilityByName("ember_spirit_fire_remnant_30lvl")
	self.cursor = self:GetCursorPosition()
	if ability and #ability.remenants > 0 and ability:bIsUpgraded() then
		for _,rem in pairs(ability.remenants) do
            Timers:CreateTimer(RandomFloat(0.2, 0.6),function()
				self:CastFistRemenant(rem)
			end)
		end
	end
	self:GetCaster():EmitSound("Hero_EmberSpirit.SleightOfFist.Cast")
    local cast_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_sleight_of_fist_cast.vpcf", PATTACH_WORLDORIGIN, self:GetCaster())
    ParticleManager:SetParticleControl(cast_pfx, 0, self:GetCursorPosition())
    ParticleManager:SetParticleControl(cast_pfx, 1, Vector(self:GetSpecialValueFor("radius"), 0, 0))
    ParticleManager:ReleaseParticleIndex(cast_pfx)

	local max_shuffles = self:bIsUpgraded() and 3 or 1
	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCursorPosition(), nil, self:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST, false)
	if #units > 0 then	
		local target_near
		local len
		local attack_interval = self:GetSpecialValueFor("attack_interval")
		local t = {}
		local mod = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_ember_spirit_sleight_of_fist_30lvl_caster", {})
		for _,unit in pairs(units) do
			for i=1,max_shuffles do
				unit:AddNewModifier(self:GetCaster(), self, "modifier_ember_spirit_sleight_of_fist_30lvl_marker", {})
			end
			table.insert(t, unit)
			_len = (self:GetCaster():GetAbsOrigin() - unit:GetAbsOrigin()):Length2D()
			if not target_near or (len < (target_near:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Length2D()) then
				target_near = unit
				len = _len
			end
		end
		mod.facet = self:GetSpecialValueFor("min_enemies_for_double_sleight") > 0 and #units >= self:GetSpecialValueFor("min_enemies_for_double_sleight")
		mod.target_near = target_near
		if mod.facet then
			mod.target_near:AddNewModifier(self:GetCaster(), self, "modifier_ember_spirit_sleight_of_fist_30lvl_marker", {})
		end
		mod.targets_list = t
		mod.targets = table.shuffle(t)
		mod.max_shuffles = max_shuffles
		mod:OnIntervalThink()
		mod:StartIntervalThink(attack_interval)
	end
end

function ember_spirit_sleight_of_fist_30lvl:CastFistRemenant(remenant)
	if not remenant.active then
		return
	end
	local direction = (self.cursor - remenant:GetAbsOrigin()):Normalized()

	local iParticleID = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_fire_remnant.vpcf", PATTACH_CUSTOMORIGIN, nil)
    ParticleManager:SetParticleControl(iParticleID, 0, remenant:GetAbsOrigin())
    ParticleManager:SetParticleFoWProperties(iParticleID, 0, -1, 500)
    ParticleManager:SetParticleControlEnt(iParticleID, 1, self:GetCaster(), PATTACH_CUSTOMORIGIN_FOLLOW, nil, remenant:GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(iParticleID, 2, Vector(4, 0, 0))
    remenant:AddNoDraw()
    Timers:CreateTimer(0.3,function()
        ParticleManager:DestroyParticle(iParticleID, true)
        ParticleManager:ReleaseParticleIndex(iParticleID)
        remenant:RemoveNoDraw()
    end)

	local len = math.min((self.cursor - remenant:GetAbsOrigin()):Length2D(), self:GetCastRange(self.cursor, nil))
	local cast_position = direction * len + remenant:GetAbsOrigin()
	remenant:EmitSound("Hero_EmberSpirit.SleightOfFist.Cast")
    local cast_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_sleight_of_fist_cast.vpcf", PATTACH_WORLDORIGIN, remenant)
    ParticleManager:SetParticleControl(cast_pfx, 0, cast_position)
    ParticleManager:SetParticleControl(cast_pfx, 1, Vector(self:GetSpecialValueFor("radius"), 0, 0))
    ParticleManager:ReleaseParticleIndex(cast_pfx)


	local max_shuffles = self:bIsUpgraded() and 3 or 1
	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), cast_position, nil, self:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST, false)
	if #units > 0 then	
		local target_near
		local len
		local attack_interval = self:GetSpecialValueFor("attack_interval")
		local t = {}
		local mod = remenant:AddNewModifier(self:GetCaster(), self, "modifier_ember_spirit_sleight_of_fist_30lvl_remenant", {pos_x = remenant:GetAbsOrigin().x, pos_y = remenant:GetAbsOrigin().y, pos_z = remenant:GetAbsOrigin().z})
		for _,unit in pairs(units) do
			for i=1,max_shuffles do
				unit:AddNewModifier(self:GetCaster(), self, "modifier_ember_spirit_sleight_of_fist_30lvl_marker", {})
			end
			table.insert(t, unit)
			_len = (self:GetCaster():GetAbsOrigin() - unit:GetAbsOrigin()):Length2D()
			if not target_near or (len < (target_near:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Length2D()) then
				target_near = unit
				len = _len
			end
		end
		mod.facet = self:GetSpecialValueFor("min_enemies_for_double_sleight") > 0 and #units >= self:GetSpecialValueFor("min_enemies_for_double_sleight")
		mod.target_near = target_near
		if mod.facet then
			mod.target_near:AddNewModifier(self:GetCaster(), self, "modifier_ember_spirit_sleight_of_fist_30lvl_marker", {})
		end
		mod.targets_list = t
		mod.targets = table.shuffle(t)
		mod.max_shuffles = max_shuffles
		
		mod.iParticleID = iParticleID
		mod:OnIntervalThink()
		mod:StartIntervalThink(attack_interval)
	end
end

LinkLuaModifier("modifier_ember_spirit_sleight_of_fist_30lvl_marker", "heroes/ember_spirit/ember_spirit_sleight_of_fist_30lvl.lua", LUA_MODIFIER_MOTION_NONE)

modifier_ember_spirit_sleight_of_fist_30lvl_marker = class({})
--Classifications template
function modifier_ember_spirit_sleight_of_fist_30lvl_marker:IsHidden()
	return true
end

function modifier_ember_spirit_sleight_of_fist_30lvl_marker:IsDebuff()
	return true
end

function modifier_ember_spirit_sleight_of_fist_30lvl_marker:IsPurgable()
	return false
end

function modifier_ember_spirit_sleight_of_fist_30lvl_marker:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_ember_spirit_sleight_of_fist_30lvl_marker:IsStunDebuff()
	return false
end

function modifier_ember_spirit_sleight_of_fist_30lvl_marker:RemoveOnDeath()
	return true
end

function modifier_ember_spirit_sleight_of_fist_30lvl_marker:DestroyOnExpire()
	return true
end

function modifier_ember_spirit_sleight_of_fist_30lvl_marker:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_ember_spirit_sleight_of_fist_30lvl_marker:GetEffectName()
	return "particles/units/heroes/hero_ember_spirit/ember_spirit_sleight_of_fist_targetted_marker.vpcf"
end

function modifier_ember_spirit_sleight_of_fist_30lvl_marker:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

LinkLuaModifier("modifier_ember_spirit_sleight_of_fist_30lvl_caster", "heroes/ember_spirit/ember_spirit_sleight_of_fist_30lvl.lua", LUA_MODIFIER_MOTION_NONE)

modifier_ember_spirit_sleight_of_fist_30lvl_caster = class({})
--Classifications template
function modifier_ember_spirit_sleight_of_fist_30lvl_caster:IsHidden()
	return true
end

function modifier_ember_spirit_sleight_of_fist_30lvl_caster:IsDebuff()
	return false
end

function modifier_ember_spirit_sleight_of_fist_30lvl_caster:IsPurgable()
	return false
end

function modifier_ember_spirit_sleight_of_fist_30lvl_caster:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_ember_spirit_sleight_of_fist_30lvl_caster:IsStunDebuff()
	return false
end

function modifier_ember_spirit_sleight_of_fist_30lvl_caster:RemoveOnDeath()
	return true
end

function modifier_ember_spirit_sleight_of_fist_30lvl_caster:DestroyOnExpire()
	return true
end

function modifier_ember_spirit_sleight_of_fist_30lvl_caster:OnCreated(data)
	if IsServer() then
		self.sleight_caster_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_sleight_of_fist_caster.vpcf", PATTACH_WORLDORIGIN, self:GetParent())
		ParticleManager:SetParticleControl(self.sleight_caster_particle, 0, self:GetCaster():GetAbsOrigin())
		ParticleManager:SetParticleControlForward(self.sleight_caster_particle, 1, self:GetCaster():GetForwardVector())
		
		self:GetParent():AddNoDraw()
		self:GetAbility():SetActivated(false)

		self.shuffle_count = 1
		self.total_ougoing = 100
		self.original_position = self:GetCaster():GetAbsOrigin()
		self.last_position = self:GetCaster():GetAbsOrigin()
	end
end

function modifier_ember_spirit_sleight_of_fist_30lvl_caster:OnDestroy()
	if IsServer() then
		ParticleManager:DestroyParticle(self.sleight_caster_particle, false)
		ParticleManager:ReleaseParticleIndex(self.sleight_caster_particle)
	
		self:GetParent():RemoveNoDraw()
		self:GetAbility():SetActivated(true)
		
		local trail_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_sleightoffist_trail.vpcf", PATTACH_CUSTOMORIGIN, nil)
		ParticleManager:SetParticleControl(trail_pfx, 0, self.last_position)
		ParticleManager:SetParticleControl(trail_pfx, 1, self.original_position)
		ParticleManager:ReleaseParticleIndex(trail_pfx)
		if not self:GetParent():HasModifier("modifier_fire_remnant_motion") then
			FindClearSpaceForUnit(self:GetParent(), self.original_position, true)
		end
	end
end

function modifier_ember_spirit_sleight_of_fist_30lvl_caster:OnIntervalThink()
	--находим случайного живого врага для удара
	local target,key = table.random_with_condition(self.targets, function(tbl, k, current_target)
		if current_target and not current_target:IsNull() and current_target:IsAlive() and not current_target:IsAttackImmune() then
			return true
		end
		return false
	end)
	--если нет врага для удара или мы уже ударили всех врагов
	while not target or #self.targets == 0 do
		if self.facet then
			self.facet = false
			self.total_ougoing = 50
			self:GetParent():PerformAttack(self.target_near, true, true, true, false, false, false, false)
			self.target_near:RemoveModifierByName("modifier_ember_spirit_sleight_of_fist_30lvl_marker")
			self.total_ougoing = 100
			return
		end
		self.shuffle_count = self.shuffle_count + 1
		-- print(self.shuffle_count)
		if self.shuffle_count > self.max_shuffles then
			self:Destroy()
			return
		end
		if self.shuffle_count == 2 then
			self.total_ougoing = 30
		elseif self.shuffle_count == 3 then
			self.total_ougoing = 10
		end
		self.targets = table.shuffle(self.targets_list)
		target,key = table.random_with_condition(self.targets, function(tbl, k, current_target)
			if current_target and not current_target:IsNull() and current_target:IsAlive() and not current_target:IsAttackImmune() then
				return true
			end
			return false
		end)
	end

	self:GetParent():EmitSound("Hero_EmberSpirit.SleightOfFist.Damage")
	local slash_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_sleightoffist_tgt.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
	ParticleManager:SetParticleControl(slash_pfx, 0, target:GetAbsOrigin())
	ParticleManager:ReleaseParticleIndex(slash_pfx)

	local trail_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_sleightoffist_trail.vpcf", PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(trail_pfx, 0, target:GetAbsOrigin())
	ParticleManager:SetParticleControl(trail_pfx, 1, self.last_position)
	ParticleManager:ReleaseParticleIndex(trail_pfx)

	self.last_position = target:GetAbsOrigin() + RandomVector(64)
	self:GetParent():SetAbsOrigin(self.last_position)
	self:GetParent():PerformAttack(target, true, true, true, false, false, false, false)
	table.remove(self.targets, key)
	target:RemoveModifierByName("modifier_ember_spirit_sleight_of_fist_30lvl_marker")
end

function modifier_ember_spirit_sleight_of_fist_30lvl_caster:CheckState()
	return {
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_MAGIC_IMMUNE] = true,
		-- [MODIFIER_STATE_ROOTED] = true,
		[MODIFIER_STATE_UNSELECTABLE] = true,
		-- [MODIFIER_STATE_STUNNED] = true
	}
end

function modifier_ember_spirit_sleight_of_fist_30lvl_caster:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_IGNORE_CAST_ANGLE,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE
	}
end

function modifier_ember_spirit_sleight_of_fist_30lvl_caster:GetModifierPreAttack_BonusDamage(keys)
	return self:GetAbility():GetSpecialValueFor("bonus_hero_damage")
end

function modifier_ember_spirit_sleight_of_fist_30lvl_caster:GetModifierIgnoreCastAngle()
	return 1
end

function modifier_ember_spirit_sleight_of_fist_30lvl_caster:GetModifierTotalDamageOutgoing_Percentage(data)
	if data and data.damage_category == DOTA_DAMAGE_CATEGORY_ATTACK then
		return self.total_ougoing - 100
	end
	return 100
end





















LinkLuaModifier("modifier_ember_spirit_sleight_of_fist_30lvl_remenant", "heroes/ember_spirit/ember_spirit_sleight_of_fist_30lvl.lua", LUA_MODIFIER_MOTION_NONE)

modifier_ember_spirit_sleight_of_fist_30lvl_remenant = class({})
--Classifications template
function modifier_ember_spirit_sleight_of_fist_30lvl_remenant:IsHidden()
	return true
end

function modifier_ember_spirit_sleight_of_fist_30lvl_remenant:IsDebuff()
	return false
end

function modifier_ember_spirit_sleight_of_fist_30lvl_remenant:IsPurgable()
	return false
end

function modifier_ember_spirit_sleight_of_fist_30lvl_remenant:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_ember_spirit_sleight_of_fist_30lvl_remenant:IsStunDebuff()
	return false
end

function modifier_ember_spirit_sleight_of_fist_30lvl_remenant:RemoveOnDeath()
	return true
end

function modifier_ember_spirit_sleight_of_fist_30lvl_remenant:DestroyOnExpire()
	return true
end

function modifier_ember_spirit_sleight_of_fist_30lvl_remenant:OnCreated(data)
	if IsServer() then
		self.crit_mod2 = self:GetCaster():FindModifierByName("modifier_item_greater_crit_lua")
		self.crit_mod1 = self:GetCaster():FindModifierByName("modifier_item_lesser_crit_lua")

		self.sleight_caster_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_sleight_of_fist_caster.vpcf", PATTACH_WORLDORIGIN, self:GetCaster())
		ParticleManager:SetParticleControl(self.sleight_caster_particle, 0, self:GetParent():GetAbsOrigin())
		ParticleManager:SetParticleControlForward(self.sleight_caster_particle, 1, self:GetParent():GetForwardVector())
		
		-- self:GetParent():AddNoDraw()
		-- self:GetAbility():SetActivated(false)

		self.shuffle_count = 1
		self.total_ougoing = 100
		self.original_position = Vector(data.pos_x, data.pos_y, data.pos_z)
		self.last_position = Vector(data.pos_x, data.pos_y, data.pos_z)
	end
end

function modifier_ember_spirit_sleight_of_fist_30lvl_remenant:OnDestroy()
	if IsServer() then
		ParticleManager:DestroyParticle(self.sleight_caster_particle, false)
		ParticleManager:ReleaseParticleIndex(self.sleight_caster_particle)
	
		-- self:GetParent():RemoveNoDraw()
		-- self:GetAbility():SetActivated(true)
		
		local trail_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_sleightoffist_trail.vpcf", PATTACH_CUSTOMORIGIN, nil)
		ParticleManager:SetParticleControl(trail_pfx, 0, self.last_position)
		ParticleManager:SetParticleControl(trail_pfx, 1, self.original_position)
		ParticleManager:ReleaseParticleIndex(trail_pfx)

		FindClearSpaceForUnit(self:GetParent(), self.original_position, true)
	end
end

function modifier_ember_spirit_sleight_of_fist_30lvl_remenant:OnIntervalThink()
	--находим случайного живого врага для удара
	local target,key = table.random_with_condition(self.targets, function(tbl, k, current_target)
		if current_target and not current_target:IsNull() and current_target:IsAlive() and not current_target:IsAttackImmune() then
			return true
		end
		return false
	end)
	--если нет врага для удара или мы уже ударили всех врагов
	while not target or #self.targets == 0 do
		if self.facet then
			self.facet = false
			self.total_ougoing = 50
			self:PerformAttack(self.target_near, true, true, true, false, false, true, false)
			self.target_near:RemoveModifierByName("modifier_ember_spirit_sleight_of_fist_30lvl_marker")
			self.total_ougoing = 100
			return
		end
		self.shuffle_count = self.shuffle_count + 1
		-- print(self.shuffle_count)
		if self.shuffle_count > self.max_shuffles then
			self:Destroy()
			return
		end
		if self.shuffle_count == 2 then
			self.total_ougoing = 30
		elseif self.shuffle_count == 3 then
			self.total_ougoing = 10
		end
		self.targets = table.shuffle(self.targets_list)
		target,key = table.random_with_condition(self.targets, function(tbl, k, current_target)
			if current_target and not current_target:IsNull() and current_target:IsAlive() and not current_target:IsAttackImmune() then
				return true
			end
			return false
		end)
	end

	self:GetParent():EmitSound("Hero_EmberSpirit.SleightOfFist.Damage")
	local slash_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_sleightoffist_tgt.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
	ParticleManager:SetParticleControl(slash_pfx, 0, target:GetAbsOrigin())
	ParticleManager:ReleaseParticleIndex(slash_pfx)

	local trail_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_sleightoffist_trail.vpcf", PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(trail_pfx, 0, target:GetAbsOrigin())
	ParticleManager:SetParticleControl(trail_pfx, 1, self.last_position)
	ParticleManager:ReleaseParticleIndex(trail_pfx)

	self.last_position = target:GetAbsOrigin() + RandomVector(64)
	self:GetParent():SetAbsOrigin(self.last_position)
	self:PerformAttack(target, true, true, true, false, false, true, true)
	table.remove(self.targets, key)
	target:RemoveModifierByName("modifier_ember_spirit_sleight_of_fist_30lvl_marker")
end

function modifier_ember_spirit_sleight_of_fist_30lvl_remenant:PerformAttack(hTarget, bUseCastAttackOrb, bProcessProcs, bSkipCooldown, bIgnoreInvis, bUseProjectile, bFakeAttack, bNeverMiss)
	local crit_mult = 100
	if self.crit_mod then
		crit_mult = self.crit_mod:GetModifierPreAttack_CriticalStrike({
			target = hTarget
		}) or crit_mult
	end
	if self.crit_mod2 then
		crit_mult = self.crit_mod2:GetModifierPreAttack_CriticalStrike({
			target = hTarget
		}) or crit_mult
	end
	self:GetCaster():PerformAttack(hTarget, bUseCastAttackOrb, bProcessProcs, bSkipCooldown, bIgnoreInvis, bUseProjectile, bFakeAttack, bNeverMiss)
	local damage = (self:GetCaster():GetAverageTrueAttackDamage(nil) + self:GetAbility():GetSpecialValueFor("bonus_hero_damage"))
	ApplyDamage({
		victim = hTarget,
		attacker = self:GetCaster(),
		damage = damage * self.total_ougoing / 100 * crit_mult / 100 * 0.8,
		damage_type = DAMAGE_TYPE_PHYSICAL,
		damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL,
		ability = self:GetAbility()
	})
end