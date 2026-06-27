puck_dream_coil_lua = class({})

function puck_dream_coil_lua:GetAOERadius()
	return self:GetSpecialValueFor("coil_radius")
end

function puck_dream_coil_lua:OnAbilityUpgrade(hUpgradeAbility)
	if not self.puck_illusory_orb_30lvl and hUpgradeAbility:GetAbilityName() == "puck_illusory_orb" and hUpgradeAbility:bIsUpgraded() then
		self.puck_illusory_orb_30lvl = true
		local abi = self:GetCaster():AddAbility("puck_illusory_orb_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("puck_illusory_orb", "puck_illusory_orb_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_puck_illusory_orb_30lvl", {})
	end
	if not self.puck_waning_rift_30lvl and hUpgradeAbility:GetAbilityName() == "puck_waning_rift_lua" and hUpgradeAbility:bIsUpgraded() then
		self.puck_waning_rift_30lvl = true
		local abi = self:GetCaster():AddAbility("puck_waning_rift_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("puck_waning_rift_lua", "puck_waning_rift_30lvl", false, true)
	end
	if not self.puck_phase_shift_30lvl and hUpgradeAbility:GetAbilityName() == "puck_phase_shift_lua" and hUpgradeAbility:bIsUpgraded() then
		self.puck_phase_shift_30lvl = true
		local abi = self:GetCaster():AddAbility("puck_phase_shift_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("puck_phase_shift_lua", "puck_phase_shift_30lvl", false, true)
	end
end

function puck_dream_coil_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "puck_dream_coil_30lvl"
    end
    return "puck_dream_coil"
end

function puck_dream_coil_lua:OnSpellStart()
	local center = self:GetCursorPosition()
	center.z = GetGroundHeight(center, nil)
	local coil_radius = self:GetSpecialValueFor("coil_radius")
	local coil_initial_damage = self:GetSpecialValueFor("coil_initial_damage")
	local duration = self:GetSpecialValueFor("duration")
	local thinker = CreateModifierThinker(self:GetCaster(), self, "modifier_puck_dream_coil_lua_thinker", {duration = self:GetSpecialValueFor("duration")}, center, self:GetCaster():GetTeamNumber(), false)
	EmitSoundOnLocationWithCaster( center, "Hero_Puck.Dream_Coil", self:GetCaster() )

	local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), center, nil, coil_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)

	for _,enemy in pairs(enemies) do
		ApplyDamage({
			victim = enemy,
			attacker = self:GetCaster(),
			damage = coil_initial_damage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			damage_flags = 0,
			ability = self
		})
		if not enemy:IsDebuffImmune() then
			enemy:AddNewModifier(self:GetCaster(), self, "modifier_puck_dream_coil_lua", {duration = self:GetSpecialValueFor("coil_duration"), pos_x = center.x, pos_y = center.y, pos_z = center.z})
			enemy:AddNewModifier(self:GetCaster(), self, "modifier_stunned", {duration = self:GetSpecialValueFor("stun_duration") * (1 - enemy:GetStatusResistance())})
		end
	end
	if self:GetSpecialValueFor("attack_rate_pct") > 0 then
		self.projectile_name = self:GetCaster():GetRangedProjectileName()
		self.projectile_speed = self:GetCaster():GetProjectileSpeed()
		local delay = self:GetCaster():GetSecondsPerAttack(false) * self:GetSpecialValueFor("attack_rate_pct") / 100
		Timers:CreateTimer(delay,function()
			local re = false
			for _,enemy in pairs(enemies) do
				local modifier = enemy:FindModifierByName("modifier_puck_dream_coil_lua")
				if modifier and modifier:GetStackCount() == 0 then
					re = true
					local info = {
						Target = enemy,
						-- Source = self:GetCaster(),
						Ability = self,	
						vSourceLoc = center,
						EffectName = self.projectile_name,
						iMoveSpeed = self.projectile_speed,
						bDodgeable = true,
						-- bIsAttack = true,
					}
					ProjectileManager:CreateTrackingProjectile(info)
				end
			end
			if re then
				return delay
			end
		end)
	end
end

function puck_dream_coil_lua:OnProjectileHit( target, location )
	if not target then return end
	self:GetCaster():PerformAttack(target,true,true,true,false,false,false,false)
end

LinkLuaModifier( "modifier_puck_dream_coil_lua", "heroes/puck/puck_dream_coil_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_puck_illusory_orb_30lvl", "heroes/puck/puck_dream_coil_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_puck_dream_coil_lua_thinker", "heroes/puck/puck_dream_coil_lua.lua", LUA_MODIFIER_MOTION_NONE )

modifier_puck_dream_coil_lua_thinker = class({})

function modifier_puck_dream_coil_lua_thinker:DestroyOnExpire()
	return true
end

function modifier_puck_dream_coil_lua_thinker:OnCreated()
	if not IsServer() then
		return
	end
	self.effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_puck/puck_dreamcoil.vpcf", PATTACH_WORLDORIGIN, self:GetParent() )
	ParticleManager:SetParticleControl( self.effect_cast, 0, self:GetParent():GetAbsOrigin() )
	self:AddParticle(self.effect_cast, false, false, -1, false, false)
end

function modifier_puck_dream_coil_lua_thinker:OnDestroy()
	if not IsServer() then
		return
	end
	UTIL_Remove(self:GetParent())
end

modifier_puck_dream_coil_lua = class({})
--Classifications template
function modifier_puck_dream_coil_lua:IsHidden()
	return self:GetStackCount() == 1
end

function modifier_puck_dream_coil_lua:IsDebuff()
	return true
end

function modifier_puck_dream_coil_lua:IsPurgable()
	return false
end

function modifier_puck_dream_coil_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_puck_dream_coil_lua:IsStunDebuff()
	return false
end

function modifier_puck_dream_coil_lua:RemoveOnDeath()
	return true
end

function modifier_puck_dream_coil_lua:DestroyOnExpire()
	return true
end

function modifier_puck_dream_coil_lua:CheckState()
	return {
		[MODIFIER_STATE_TETHERED] = self:GetStackCount() == 0 or nil
	}
end

function modifier_puck_dream_coil_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_puck_dream_coil_lua:OnCreated(data)
	if not IsServer() then
		return
	end
	self:SetStackCount(0)
	self.coil_break_radius = self:GetAbility():GetSpecialValueFor("coil_break_radius")
	self.center = Vector(data.pos_x, data.pos_y, data.pos_z)
	self.effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_puck/puck_dreamcoil_tether.vpcf", PATTACH_ABSORIGIN, self:GetParent() )
	ParticleManager:SetParticleControl( self.effect_cast, 0, self.center )
	ParticleManager:SetParticleControlEnt(self.effect_cast,1,self:GetParent(),PATTACH_POINT_FOLLOW,"attach_hitloc",self:GetParent():GetOrigin(),true)
	self:AddParticle(self.effect_cast, false, false, -1, false, false)
	self:StartIntervalThink(FrameTime())
end

function modifier_puck_dream_coil_lua:OnIntervalThink()
	if self:GetStackCount() == 1 then
		self:Destroy()
		return
	end
	if (self:GetParent():GetAbsOrigin() - self.center):Length2D() > self.coil_break_radius then
		ApplyDamage({
			victim = self:GetParent(),
			attacker = self:GetCaster(),
			damage = self:GetAbility():GetSpecialValueFor("coil_break_damage"),
			damage_type = DAMAGE_TYPE_MAGICAL,
			damage_flags = 0,
			ability = self:GetAbility()
		})
		local duration = self:GetAbility():GetSpecialValueFor("coil_stun_duration") * (1 - self:GetParent():GetStatusResistance())
		self:SetStackCount(1)
		self:StartIntervalThink(duration)
		ParticleManager:DestroyParticle(self.effect_cast, true)
		ParticleManager:ReleaseParticleIndex(self.effect_cast)
		EmitSoundOn( "Hero_Puck.Dream_Coil_Snap", self:GetParent() )
		if not self:GetParent():IsAlive() then
			return
		end
		self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_stunned", {duration = duration})

		if self:GetAbility():bIsUpgraded() then
			local parent = self:GetParent()
			local caster = self:GetCaster()
			local ability = self:GetAbility()
			Timers:CreateTimer(FrameTime(), function()
				if not parent or parent:IsNull() or not parent:IsAlive() then return end
				if parent:IsInvulnerable() then return FrameTime() end
				center = parent:GetAbsOrigin()
				center.z = GetGroundHeight(center, nil)
				local thinker = CreateModifierThinker(caster, ability, "modifier_puck_dream_coil_lua_thinker", {duration = ability:GetSpecialValueFor("coil_duration")}, center, caster:GetTeamNumber(), false)
				EmitSoundOnLocationWithCaster( center, "Hero_Puck.Dream_Coil", caster )
				parent:AddNewModifier(caster, ability, "modifier_puck_dream_coil_lua", {duration = ability:GetSpecialValueFor("coil_duration"), pos_x = center.x, pos_y = center.y, pos_z = center.z })	
			end)
		end
	end
end

modifier_puck_illusory_orb_30lvl = class({})
--Classifications template
function modifier_puck_illusory_orb_30lvl:IsHidden()
	return true
end

function modifier_puck_illusory_orb_30lvl:IsDebuff()
	return false
end

function modifier_puck_illusory_orb_30lvl:IsPurgable()
	return false
end

function modifier_puck_illusory_orb_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_puck_illusory_orb_30lvl:IsStunDebuff()
	return false
end

function modifier_puck_illusory_orb_30lvl:RemoveOnDeath()
	return false
end

function modifier_puck_illusory_orb_30lvl:DestroyOnExpire()
	return false
end

function modifier_puck_illusory_orb_30lvl:OnCreated()
	if not IsServer() then
		return
	end
	self.orb_ability = self:GetCaster():FindAbilityByName("puck_illusory_orb_30lvl")
	self.jaunt_ability = self:GetCaster():FindAbilityByName("puck_ethereal_jaunt")
end

function modifier_puck_illusory_orb_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
		MODIFIER_EVENT_ON_ABILITY_START
	}
end

function modifier_puck_illusory_orb_30lvl:CustomOnAbilityFullyCast(data)
	if data.unit == self:GetParent() then
		if data.ability == self.jaunt_ability then
			local pos = GetClearSpaceForUnit(self:GetParent(), ProjectileManager:GetLinearProjectileLocation(self.proj + 1))
			FindClearSpaceForUnit(self:GetParent(), pos, true)
			if self:GetAbility():GetSpecialValueFor("special_bonus_facet_puck_curveball") > 0 then
				ProjectileManager:DestroyLinearProjectile(self.proj + 1)
			end
			self.jaunt_ability:SetActivated(false)
		end
	end
end

function modifier_puck_illusory_orb_30lvl:CustomOnAbilityStart(data)
	if data.unit == self:GetParent() then
		if data.ability == self.orb_ability then
			self.proj = ProjectileManager:CreateLinearProjectile({
				iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_NONE,
				iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
				iUnitTargetType = DOTA_UNIT_TARGET_NONE,
				fExpireTime = GameRules:GetGameTime() + 0.01,
			})
		end
	end
end