sniper_assassinate_lua = class({})

LinkLuaModifier( "modifier_sniper_assassinate_lua", "abilities/sniper_assassinate_lua", LUA_MODIFIER_MOTION_NONE )

function sniper_assassinate_lua:GetCastPoint()
	if self:GetCaster():HasScepter() then
		return 0.5
	end

	return 2
end

function sniper_assassinate_lua:OnAbilityPhaseStart()
	self.modifier = self:GetCursorTarget():AddNewModifier(self:GetCaster(), self, "modifier_sniper_assassinate_lua", {})
	self.modifier2 = self:GetCursorTarget():AddNewModifier(self:GetCaster(), self, "modifier_truesight", {})
end

function sniper_assassinate_lua:OnAbilityPhaseInterrupted()
	if self.modifier then
		self.modifier:Destroy()
	end
	if self.modifier2 then
		self.modifier2:Destroy()
	end
end

function sniper_assassinate_lua:OnSpellStart()
	self.proj_id = ProjectileManager:CreateTrackingProjectile({
		Target = self:GetCursorTarget(),
		Source = self:GetCaster(),
		Ability = self,	
		
		EffectName = "particles/units/heroes/hero_sniper/sniper_assassinate.vpcf",
		iMoveSpeed = self:GetSpecialValueFor("projectile_speed"),
		bDodgeable = true,
	})
	self.modifier = self:GetCursorTarget():AddNewModifier(self:GetCaster(), self, "modifier_sniper_assassinate_lua", {proj_id = self.proj_id})

	EmitSoundOn( "Ability.Assassinate", self:GetCaster() )
	EmitSoundOn( "Hero_Sniper.AssassinateProjectile", self:GetCaster() )
end

function sniper_assassinate_lua:OnProjectileHit( target, location )
	if not target then
		return
	end
	if target:TriggerSpellAbsorb(self) then
		return
	end
	if target:TriggerSpellReflect(self) then
		return
	end
	if self:GetCaster():HasScepter() then
		target:AddNewModifier(self:GetCaster(), self, "modifier_stunned", {duration = self:GetSpecialValueFor("scepter_stun_duration") * (1 - target:GetStatusResistance())})
	end
	self:GetCaster():PerformAttack(target, true, true, true, true, false, false, true)
	ApplyDamage({
		victim = target,
		attacker = self:GetCaster(),
		damage = self:GetSpecialValueFor("damage"),
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = 0,
		ability = self
	})
	EmitSoundOn( "Hero_Sniper.AssassinateDamage", target )
	if not target:IsAlive() then
		self:EndCooldown()
	end
	self.modifier.hitted = true
	self.modifier:Destroy()
	self.modifier2:Destroy()
end

modifier_sniper_assassinate_lua = class({})
--Classifications template
function modifier_sniper_assassinate_lua:IsHidden()
	return false
end

function modifier_sniper_assassinate_lua:IsDebuff()
	return true
end

function modifier_sniper_assassinate_lua:IsPurgable()
	return false
end

function modifier_sniper_assassinate_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_sniper_assassinate_lua:IsStunDebuff()
	return false
end

function modifier_sniper_assassinate_lua:RemoveOnDeath()
	return true
end

function modifier_sniper_assassinate_lua:DestroyOnExpire()
	return true
end

function modifier_sniper_assassinate_lua:OnCreated(kv)
	if not IsServer() then
		return
	end
	self.proj_id = kv.proj_id
	local effect_cast = ParticleManager:CreateParticleForTeam( "particles/units/heroes/hero_sniper/sniper_crosshair.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent(), self:GetCaster():GetTeamNumber() )
	self:AddParticle(effect_cast,false,false,-1,false,true)

	self.hitted = false
	self:StartIntervalThink(FrameTime())
end

function modifier_sniper_assassinate_lua:OnRefresh(kv)
	if not IsServer() then
		return
	end
	self.proj_id = kv.proj_id
end

function modifier_sniper_assassinate_lua:OnIntervalThink()
	if self:GetParent():IsInvulnerable() then
		self:GetCaster():Stop()
		self:Destroy()
	end
	if self.proj_id and not ProjectileManager:IsValidProjectile(self.proj_id) then
		self:GetAbility().modifier2:Destroy()
		self:GetAbility().modifier:Destroy()
	end
end

function modifier_sniper_assassinate_lua:OnDestroy()
	if not IsServer() then
		return
	end
	if not self.hitted then
		self:GetCaster():Stop()
	end
end

function modifier_sniper_assassinate_lua:CheckState()
	return {
		[MODIFIER_STATE_PROVIDES_VISION] = true
	}
end

function modifier_sniper_assassinate_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROVIDES_FOW_POSITION
	}
end

function modifier_sniper_assassinate_lua:GetModifierProvidesFOWVision()
	return 1
end