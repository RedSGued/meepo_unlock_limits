alchemist_unstable_concoction_lua = class({})
alchemist_unstable_concoction_throw_lua = class({})

function alchemist_unstable_concoction_throw_lua:GetAOERadius()
	return self:GetSpecialValueFor("midair_explosion_radius")
end

function alchemist_unstable_concoction_lua:GetCooldown(iLevel)
	local pct = self:GetSpecialValueFor("chemical_rage_cooldown_reduction_pct")
	if pct > 0 and (self:GetCaster():HasModifier("modifier_alchemist_chemical_rage_lua") or self:GetCaster():HasModifier("modifier_alchemist_chemical_rage")) then
		return self.BaseClass.GetCooldown(self, iLevel) * (1 - pct / 100)
	end
	return self.BaseClass.GetCooldown(self, iLevel)
end

function alchemist_unstable_concoction_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "alchemist_unstable_concoction_30lvl"
    end
    return "alchemist_unstable_concoction"
end

function alchemist_unstable_concoction_throw_lua:GetBehavior()
	if self:bIsUpgraded() then
		return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_UNIT_TARGET + DOTA_ABILITY_BEHAVIOR_AOE + DOTA_ABILITY_BEHAVIOR_HIDDEN
	end
	return DOTA_ABILITY_BEHAVIOR_UNIT_TARGET + DOTA_ABILITY_BEHAVIOR_AOE + DOTA_ABILITY_BEHAVIOR_HIDDEN
end

function alchemist_unstable_concoction_lua:OnAbilityUpgrade(hUpgradeAbility)
	if not self.alchemist_acid_spray_30lvl and hUpgradeAbility:GetAbilityName() == "alchemist_acid_spray" and hUpgradeAbility:bIsUpgraded() then
		self.alchemist_acid_spray_30lvl = true
		local abi = self:GetCaster():AddAbility("alchemist_acid_spray_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("alchemist_acid_spray", "alchemist_acid_spray_30lvl", false, true)
	end
	if not self.alchemist_corrosive_weaponry_30lvl and hUpgradeAbility:GetAbilityName() == "alchemist_corrosive_weaponry" and hUpgradeAbility:bIsUpgraded() then
		self.alchemist_corrosive_weaponry_30lvl = true
		local abi = self:GetCaster():AddAbility("alchemist_corrosive_weaponry_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("alchemist_corrosive_weaponry", "alchemist_corrosive_weaponry_30lvl", false, true)
	end
end

function alchemist_unstable_concoction_throw_lua:OnUpgrade()
	local abi = self:GetCaster():FindAbilityByName("alchemist_unstable_concoction_lua")
	if abi then
        if abi:GetLevel() < self:GetLevel() then
		    abi:SetLevel(self:GetLevel())
        end
	end
end

function alchemist_unstable_concoction_lua:OnUpgrade()
	local abi = self:GetCaster():FindAbilityByName("alchemist_unstable_concoction_throw_lua")
	if abi then
        if abi:GetLevel() < self:GetLevel() then
		    abi:SetLevel(self:GetLevel())
        end
	end
end

function alchemist_unstable_concoction_lua:OnSpellStart()
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_alchemist_unstable_concoction_lua", {})
	self:GetCaster():SwapAbilities("alchemist_unstable_concoction_lua", "alchemist_unstable_concoction_throw_lua", false, true)
end

function alchemist_unstable_concoction_throw_lua:OnSpellStart()
	local brew_time = self:GetSpecialValueFor("brew_time")
	local mod = self:GetCaster():FindModifierByName("modifier_alchemist_unstable_concoction_lua")
	local target = self:GetCursorTarget()

	if mod then
		
		if target == nil then
			local point = self:GetCursorPosition()
			target = CreateUnitByName("npc_dota_companion", point, false, nil, nil, self:GetCaster():GetTeamNumber())
			target:AddNewModifier(self, nil, "modifier_bounty_hunter_shuriken_toss_lua_dummy", {})
		end

		local max_damage = self:GetSpecialValueFor("max_damage")
		local min_stun = self:GetSpecialValueFor("min_stun")
		local max_stun = self:GetSpecialValueFor("max_stun")
		local min_max = max_stun - min_stun
		local real_time = brew_time - (brew_time - mod:GetElapsedTime())
		local duration = (real_time / brew_time) * min_max + min_stun
		local damage = (real_time / brew_time) * max_damage

		local info = {
			Target = target,
			Source = self:GetCaster(),
			Ability = self,	
			
			EffectName = "particles/units/heroes/hero_alchemist/alchemist_unstable_concoction_projectile.vpcf",
			iMoveSpeed = 900,
			bDodgeable = false,
		
			bVisibleToEnemies = true,
			bProvidesVision = false,
			ExtraData = {
				duration = duration,
				damage = damage,
			}
		}
		ProjectileManager:CreateTrackingProjectile(info)

		EmitSoundOn( "Hero_Alchemist.UnstableConcoction.Throw", self:GetCaster() )
		mod:Destroy()
	else
		self:GetCaster():SwapAbilities("alchemist_unstable_concoction_lua", "alchemist_unstable_concoction_throw_lua", true, false)
	end
end

function alchemist_unstable_concoction_throw_lua:OnProjectileHit_ExtraData(hTarget, vLocation, ExtraData)
	if hTarget ~= nil then
		if hTarget:TriggerSpellAbsorb(self) then
			return
		end
		local midair_explosion_radius = self:GetSpecialValueFor("midair_explosion_radius")
		local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), hTarget:GetAbsOrigin(), nil, midair_explosion_radius,  DOTA_UNIT_TARGET_TEAM_ENEMY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _,unit in pairs(units) do
			unit:AddNewModifier(self:GetCaster(), self, "modifier_stunned", {duration = ExtraData.duration * (1 - unit:GetStatusResistance())})
			ApplyDamage({
				victim = unit,
				attacker = self:GetCaster(),
				damage = ExtraData.damage,
				damage_type = DAMAGE_TYPE_PHYSICAL,
				damage_flags = 0,
				ability = self
			})
			local abi = self:GetCaster():FindAbilityByName("alchemist_corrosive_weaponry_30lvl")
			if not abi then
				abi = self:GetCaster():FindAbilityByName("alchemist_corrosive_weaponry")
			end
			if abi and abi:GetLevel() > 0 then
				local mod = unit:FindModifierByName("modifier_alchemist_corrosive_weaponry_debuff")
				if not mod then
					local mod = unit:AddNewModifier(self:GetCaster(), abi, "modifier_alchemist_corrosive_weaponry_debuff", {duration = abi:GetSpecialValueFor("debuff_duration") * (1 - unit:GetStatusResistance())})
					mod:SetStackCount(min(ExtraData.duration + 1, abi:GetSpecialValueFor("max_stacks")))
				else
					mod:SetStackCount(min(mod:GetStackCount() + ExtraData.duration, abi:GetSpecialValueFor("max_stacks")))
				end
			end
		end

		local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_alchemist/alchemist_unstable_concoction_explosion.vpcf", PATTACH_ABSORIGIN_FOLLOW, hTarget )
		ParticleManager:SetParticleControlEnt(effect_cast,0,hTarget,PATTACH_POINT_FOLLOW,"attach_hitloc",Vector(0,0,0),true)
		ParticleManager:ReleaseParticleIndex( effect_cast )
	
		EmitSoundOn( "Hero_Alchemist.UnstableConcoction.Stun", hTarget )

		if hTarget:GetUnitName() == "npc_dota_companion" then
			UTIL_Remove(hTarget)
		end
	end
end

function alchemist_unstable_concoction_lua:Explode()
	local brew_time = self:GetSpecialValueFor("brew_time")
	local mod = self:GetCaster():FindModifierByName("modifier_alchemist_unstable_concoction_lua")
	local target = self:GetCaster()

	if mod then
		max_damage = self:GetSpecialValueFor("max_damage")
		min_stun = self:GetSpecialValueFor("min_stun")
		max_stun = self:GetSpecialValueFor("max_stun")
		min_max = max_stun - min_stun
		real_time = brew_time - (brew_time - mod:GetElapsedTime())
		duration = (real_time / brew_time) * min_max + min_stun
		damage = (real_time / brew_time) * max_damage
	end
	local midair_explosion_radius = self:GetSpecialValueFor("radius")
		
	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), target:GetAbsOrigin(), nil, midair_explosion_radius,  DOTA_UNIT_TARGET_TEAM_ENEMY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
	for _,unit in pairs(units) do
		unit:AddNewModifier(self:GetCaster(), self, "modifier_stunned", {duration = duration * (1 - unit:GetStatusResistance())})
		ApplyDamage({
			victim = unit,
			attacker = self:GetCaster(),
			damage = damage,
			damage_type = DAMAGE_TYPE_PHYSICAL,
			damage_flags = 0,
			ability = self
		})
	end
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_stunned", {duration = duration * (1 - self:GetCaster():GetStatusResistance())})

	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_alchemist/alchemist_unstable_concoction_explosion.vpcf", PATTACH_POINT, target )
	ParticleManager:SetParticleControlEnt(effect_cast,0,target,PATTACH_POINT_FOLLOW,"attach_hitloc",Vector(0,0,0),true)
	ParticleManager:ReleaseParticleIndex( effect_cast )

	EmitSoundOn( "Hero_Alchemist.UnstableConcoction.Stun", target )
end

LinkLuaModifier( "modifier_bounty_hunter_shuriken_toss_lua_dummy", "heroes/bounty_hunter/bounty_hunter_shuriken_toss_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_alchemist_unstable_concoction_lua", "heroes/alchemist/alchemist_unstable_concoction_lua.lua", LUA_MODIFIER_MOTION_NONE)

modifier_alchemist_unstable_concoction_lua = class({})
--Classifications template
function modifier_alchemist_unstable_concoction_lua:IsHidden()
	return false
end

function modifier_alchemist_unstable_concoction_lua:IsDebuff()
	return false
end

function modifier_alchemist_unstable_concoction_lua:IsPurgable()
	return false
end

function modifier_alchemist_unstable_concoction_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_alchemist_unstable_concoction_lua:IsStunDebuff()
	return false
end

function modifier_alchemist_unstable_concoction_lua:RemoveOnDeath()
	return true
end

function modifier_alchemist_unstable_concoction_lua:DestroyOnExpire()
	return true
end

function modifier_alchemist_unstable_concoction_lua:OnCreated()
	if not IsServer() then
		return
	end
	self:GetParent():StartGesture(ACT_DOTA_ALCHEMIST_CONCOCTION)
	self.brew_time = self:GetAbility():GetSpecialValueFor("brew_time")
	self.tick_halfway = false
	EmitSoundOn( "Hero_Alchemist.UnstableConcoction.Fuse", self:GetParent() )
	self:OnIntervalThink()
	self:StartIntervalThink(0.5)
end

function modifier_alchemist_unstable_concoction_lua:OnIntervalThink()
	if self.effect_cast then
		ParticleManager:DestroyParticle(self.effect_cast, false)
		ParticleManager:ReleaseParticleIndex(self.effect_cast)
	end
	local time = math.floor( self.brew_time )
	local mid = 1
	if self.tick_halfway then mid = 8 end

	self.effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_alchemist/alchemist_unstable_concoction_timer.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent() )
	ParticleManager:SetParticleControl( self.effect_cast, 1, Vector( 1, time, mid ) )
	ParticleManager:SetParticleControl( self.effect_cast, 2, Vector( 2, 0, 0 ) )

	if time<1 then
		ParticleManager:SetParticleControl( self.effect_cast, 2, Vector( 1, 0, 0 ) )
	end

	if self.brew_time <= 0 then
		self:GetAbility():Explode()
		self:Destroy()
	end
	self.tick_halfway = not self.tick_halfway
	self.brew_time = self.brew_time - 0.5
end

function modifier_alchemist_unstable_concoction_lua:OnDestroy()
	if not IsServer() then
		return
	end
	if not self:GetParent():IsAlive() then
		self:GetAbility():Explode()
	end
	StopSoundOn( "Hero_Alchemist.UnstableConcoction.Fuse", self:GetParent() )
	self:GetParent():FadeGesture(ACT_DOTA_ALCHEMIST_CONCOCTION)
	if self.effect_cast then
		ParticleManager:DestroyParticle(self.effect_cast, false)
		ParticleManager:ReleaseParticleIndex(self.effect_cast)
	end
	self:GetCaster():SwapAbilities("alchemist_unstable_concoction_lua", "alchemist_unstable_concoction_throw_lua", true, false)
end