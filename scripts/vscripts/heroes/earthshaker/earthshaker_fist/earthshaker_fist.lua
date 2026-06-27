LinkLuaModifier("modifier_earthshaker_fist_debuff", "heroes/earthshaker/earthshaker_fist/modifier_earthshaker_fist_debuff", 0)
LinkLuaModifier("modifier_fist_blocker", "heroes/earthshaker/earthshaker_fist/modifier_fist_blocker", 0)
LinkLuaModifier("modifier_creep_additive", "heroes/earthshaker/earthshaker_fist/modifier_creep_additive", 0)

earthshaker_fist = class({})

function earthshaker_fist:IsHelpAllowed(target)
    local nCasterID = self:GetCaster():GetPlayerOwnerID()
	local nTargetID = target:GetPlayerOwnerID()
	
	local bHelpAllowed = true
	
	if target:IsRealHero() and nTargetID ~= -1 then
		local bHelpDisabled = PlayerResource:IsDisableHelpSetForPlayerID(nTargetID, nCasterID)
		bHelpAllowed = not bHelpDisabled
	end
	
	return bHelpAllowed
end

function earthshaker_fist:OnUpgrade()
	self:UpdateVectorValues()
end

function earthshaker_fist:IsRefreshable()
	return false
end

function earthshaker_fist:GetVectorTargetRange()
	if self.variant == 1 then
		return self:GetSpecialValueFor("find_range_2")
	elseif self.variant == 0 then
		return self:GetSpecialValueFor("find_range_1")
	elseif self.variant == 2 then
		return self:GetSpecialValueFor("find_range_2")
	end
	-- return 150
end

function earthshaker_fist:GetVectorTargetStartRadius()
	if self.variant == 1 then
		return self:GetSpecialValueFor("radius_2")
	elseif self.variant == 0 then
		return self:GetSpecialValueFor("radius_1")
	elseif self.variant == 2 then
		return self:GetSpecialValueFor("radius_2")
	end

end

function earthshaker_fist:GetVectorTargetEndRadius()
	if self.variant == 1 then
		return self:GetSpecialValueFor("radius_2")
	elseif self.variant == 0 then
		return self:GetSpecialValueFor("radius_1")
	elseif self.variant == 2 then
		return self:GetSpecialValueFor("radius_2")
	end
end

function earthshaker_fist:GetCastRange(vLocation, hTarget)
	return 2000
end

function earthshaker_fist:Precache(ctx)
	PrecacheResource("particle", "particles/earthshaker_fist/earthshaker_fist_side.vpcf", ctx)
	PrecacheResource("particle", "particles/earthshaker_fist/earthshaker_fist_side_2.vpcf", ctx)
	PrecacheResource("particle", "particles/earthshaker_fist/earthshaker_fist_side_3.vpcf", ctx)
	PrecacheResource("particle", "amir4an/particles/earthshaker_god/amir4an_earthshaker_god_fist.vpcf", ctx)
end

function earthshaker_fist:Spawn()
	if not IsServer() then return end
    self:SetLevel(1)
	self.variant = 2
	self:UpdateVectorValues()
end

-- function earthshaker_fist:GetBehavior()
-- 	return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_VECTOR_TARGETING + DOTA_ABILITY_BEHAVIOR_NOT_LEARNABLE + DOTA_ABILITY_BEHAVIOR_IGNORE_BACKSWING
-- end

function earthshaker_fist:OnVectorCastStart(vStartLocation, vDirection)
	local caster = self:GetCaster()
	local delta =  vStartLocation - caster:GetAbsOrigin()
	local distance = delta:Length2D()
	local speed = self:GetSpecialValueFor("proj_speed")
	local info = 
	{
		Ability = self,
		EffectName = "amir4an/particles/earthshaker_god/amir4an_earthshaker_god_fist.vpcf",
		vSpawnOrigin = caster:GetAbsOrigin(),
		fDistance = distance,
		fStartRadius = self:GetSpecialValueFor("radius"),
		fEndRadius = self:GetSpecialValueFor("radius"),
		Source = caster,
		iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
		iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
		iUnitTargetType = DOTA_UNIT_TARGET_HEROES_AND_CREEPS,
		vVelocity = delta:Normalized() * speed,
		bProvidesVision = true,
		iVisionRadius = 250,
		iVisionTeamNumber = DOTA_TEAM_GOODGUYS,
		bVisibleToEnemies = true,
	}
	projectile = ProjectileManager:CreateLinearProjectile(info)
	self.sound_thinker = CreateModifierThinker(caster, self, "modifier_invulnerable", {}, caster:GetAbsOrigin(), DOTA_TEAM_NEUTRALS, false)
	self.sound_thinker:EmitSound("Earthshaker.Fist.Projectile")
end

function earthshaker_fist:DoProjDamage(target)
	local caster = self:GetCaster()
	-- if target:IsCreep() then
	-- 	target:AddNewModifier(caster, self, "modifier_creep_additive", {})
	-- end
	ApplyDamage({
		victim = target,
		attacker = caster,
		damage = self:GetAbilityDamage(),
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = self
	})
	-- target:RemoveModifierByName('modifier_creep_additive')
	target:AddNewModifier(caster, self, "modifier_earthshaker_fist_debuff", {duration=self:GetSpecialValueFor("debuff_duration") * (1 - target:GetStatusResistance())})
end

function earthshaker_fist:DoHitDamage(target, charged)
	local caster = self:GetCaster()
	if target:GetTeam() == caster:GetTeam() then return end
	target:AddNewModifier(caster, self, "modifier_creep_additive", {})
	if charged then
		caster:AddNewModifier(caster, caster:FindAbilityByName("earthshaker_enchant_totem"), "modifier_earthshaker_enchant_totem", {})
	end
	caster:PerformAttack(target, true, true, true, true, false, false, true)
	target:RemoveModifierByName('modifier_creep_additive')
	target:RemoveModifierByName('earthshaker_enchant_totem')
end

function earthshaker_fist:OnProjectileThink(vLocation)
	if self.sound_thinker then
		self.sound_thinker:SetAbsOrigin(vLocation)
	end
end

function earthshaker_fist:HitCreeps(charged, variant)
	local tmp = self.variant
	self.variant = variant
	local team = self:GetCaster():GetTeam()
	local pos1 = self:GetVectorPosition()
	local pos2 = pos1 + self:GetVectorDirection() * self:GetVectorTargetRange()
	local radius = self:GetVectorTargetStartRadius()
	local targets = FindUnitsInLine(team, pos1, pos2, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_CREEP, DOTA_UNIT_TARGET_FLAG_NOT_CREEP_HERO)
	for _, target in pairs(targets) do
		self:DoHitDamage(target, charged)
	end
	self.variant = tmp
end

function earthshaker_fist:ThirdVariant(target, distance, charged)
	if target:IsRealHero() and self:IsHelpAllowed(target) then
		local params = {
			height = 250,
			activity = ACT_DOTA_FLAIL,
			fix_duration = true,
			duration = 0.75,
			isStun = true,
			distance = 0,
			speed = 0,
		}
		local mod = target:AddNewModifier(caster, self, "modifier_generic_arc_lua", params)
		local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_earthshaker/earthshaker_totem_leap_blur.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
		if mod then
			mod:AddParticle(particle, false, false, -1, false, false)
		end
		target:StartGesture(ACT_DOTA_FLAIL)
		mod:SetEndCallback(function()
			target:FadeGesture(ACT_DOTA_FLAIL)
			self:KnockTarget(target, distance, charged)
		end)
	end
end

function earthshaker_fist:SecondVariant(target, distance, charged)
	if target:IsRealHero() and self:IsHelpAllowed(target) then
		local params = {
			height = 250,
			activity = ACT_DOTA_FLAIL,
			fix_duration = true,
			duration = 0.75,
			isStun = true,
			distance = 0,
			speed = 0,
		}
		local mod = target:AddNewModifier(caster, self, "modifier_generic_arc_lua", params)
		local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_earthshaker/earthshaker_totem_leap_blur.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
		if mod then
			mod:AddParticle(particle, false, false, -1, false, false)
		end
		target:StartGesture(ACT_DOTA_FLAIL)
		mod:SetEndCallback(function()
			target:FadeGesture(ACT_DOTA_FLAIL)
			self:KnockTarget(target, distance, charged)
		end)
	end
end

function earthshaker_fist:FirstVariant(target, distance, charged)
	local vec_dir = self:GetVectorDirection()
	local mov_dir = RotatePosition(Vector(0, 0, 0), QAngle(0, 90, 0), vec_dir)
	local pos1 = self:GetVectorPosition()
	local end_pos = pos1 + vec_dir * 100 + mov_dir * 125 + RandomVector(15)
	if target:IsRealHero() and self:IsHelpAllowed(target) then
		local params = {
			target_x = end_pos.x,
			target_y = end_pos.y,
			duration = 0.8,
			distance = (target:GetAbsOrigin() - end_pos):Length2D(),
			height = 250,
			isStun = true,
			fix_duration = true,
			activity = ACT_DOTA_FLAIL
		}
		local mod = target:AddNewModifier(caster, self, "modifier_generic_arc_lua", params)
		local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_earthshaker/earthshaker_totem_leap_blur.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
		if mod then
			mod:AddParticle(particle, false, false, -1, false, false)
		end
		target:StartGesture(ACT_DOTA_FLAIL)
		mod:SetEndCallback(function()
			target:FadeGesture(ACT_DOTA_FLAIL)
			self:KnockTarget(target, distance, charged)
		end)
	end
end

function earthshaker_fist:KnockTarget(target, distance, charged)
	self:DoHitDamage(target, charged)
	if target:IsRealHero() and self:IsHelpAllowed(target)  then
		local params = {
			dir_x = self:GetVectorDirection().x,
			dir_y = self:GetVectorDirection().y,
			speed = 750,
			distance = distance,
			height = 450,
			isStun = true,
			activity = ACT_DOTA_FLAIL
		}
		local mod = target:AddNewModifier(caster, self, "modifier_generic_arc_lua", params)
		local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_earthshaker/earthshaker_totem_leap_blur.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
		if mod then
			mod:AddParticle(particle, false, false, -1, false, false)
		end
		target:StartGesture(ACT_DOTA_FLAIL)
		if not mod then
			target:FadeGesture(ACT_DOTA_FLAIL)
		else
			mod:SetEndCallback(function()
				target:FadeGesture(ACT_DOTA_FLAIL)
			end)
		end
	end
end

function earthshaker_fist:OnProjectileHit(hTarget, vLocation)
	local caster = self:GetCaster()
	vLocation.z = GetGroundHeight(vLocation, nil)
	if not hTarget then 
		local variant = self.variant		
		if self.sound_thinker then
			self.sound_thinker:StopSound("Earthshaker.Fist.Projectile")
			UTIL_Remove(self.sound_thinker)
		end
		
		local charged = false
		if caster:HasModifier("modifier_earthshaker_enchant_totem") then
			charged = true
		end
		if variant == 0 then
			EmitSoundOnLocationWithCaster(vLocation, "Earthshaker.Fist.HitFirst", caster)
		elseif variant == 1 then
			EmitSoundOnLocationWithCaster(vLocation, "Earthshaker.Fist.HitSecond", caster)
		elseif variant == 2 then
			EmitSoundOnLocationWithCaster(vLocation, "Earthshaker.Fist.HitSecond", caster)
		end
		
		local particle_name
		if variant == 0 then
			particle_name = "particles/earthshaker_fist/earthshaker_fist_side.vpcf"
		elseif variant == 1 then
			particle_name = "particles/earthshaker_fist/earthshaker_fist_side_2.vpcf"
		elseif variant == 2 then
			particle_name = "particles/earthshaker_fist/earthshaker_fist_side_3.vpcf"
		end
		local particle = ParticleManager:CreateParticle(particle_name, PATTACH_WORLDORIGIN, caster)
		ParticleManager:SetParticleControl(particle, 0, vLocation)
		ParticleManager:SetParticleControl(particle, 1, vLocation + self:GetVectorDirection())

		local distance = self:GetSpecialValueFor("knock_distance")
		if caster:HasModifier("modifier_earthshaker_enchant_totem") then
			local abi = caster:FindAbilityByName("earthshaker_enchant_totem")
			local pct = abi:GetSpecialValueFor("totem_damage_percentage") / 100
			local additive_damage = ((caster:GetBaseDamageMax() - caster:GetBaseDamageMin()) / 2 + caster:GetBaseDamageMin()) * pct
			local additive_distance = distance * additive_damage / 250 * self:GetSpecialValueFor("additive_knock_range") / 100
			distance = distance + additive_distance
		end

		local team = caster:GetTeam() 
		local pos1 = self:GetVectorPosition()
		local pos2 = pos1 + self:GetVectorDirection() * self:GetVectorTargetRange()
		local radius = self:GetVectorTargetStartRadius()
		if variant == 0 then
			Timers:CreateTimer(0.8, function()
				self:HitCreeps(charged, 0)
			end)
		elseif variant == 1 then
			Timers:CreateTimer(0.75, function()
				self:HitCreeps(charged, 1)
			end)
		elseif variant == 2 then
			Timers:CreateTimer(0.75, function()
				self:HitCreeps(charged, 2)
			end)
		end
		local targets = FindUnitsInLine(team, pos1, pos2, nil, radius, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO, 0)
		for _, target in pairs(targets) do
			if variant == 0 then
				self:FirstVariant(target, distance, charged)
			elseif variant == 1 then
				self:SecondVariant(target, distance, charged)
			elseif variant == 2 then
				self:ThirdVariant(target, distance, charged)
			end
		end
		self.variant = (self.variant + 1) % 3
		-- if IsInToolsMode() then
		-- 	self.variant = 1
		-- end
		self:UpdateVectorValues()
		return
	end
	self:DoProjDamage(hTarget)
end