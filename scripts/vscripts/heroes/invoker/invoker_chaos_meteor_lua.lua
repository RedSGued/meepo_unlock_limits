modifier_invoker_chaos_meteor_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_chaos_meteor_lua_cast_cd", "heroes/invoker/invoker_chaos_meteor_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_invoker_chaos_meteor_lua_thinker", "heroes/invoker/invoker_chaos_meteor_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_chaos_meteor_lua_burn", "heroes/invoker/invoker_chaos_meteor_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_chaos_meteor_lua()
    local kv = OrbController:GetAbilityKV("invoker_chaos_meteor_lua")
	local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_chaos_meteor_lua_cast_cd")
    if #custom_cd > 0 then
        kv.travel_distance = 100
        kv.main_damage = 50
        kv.burn_dps = 2
    end
	if self:GetCaster():FindAbilityByName("special_bonus_unique_invoker_additional_chaos_meteors"):GetLevel() > 0 then
		local dir = self:GetCaster():GetCursorPosition() - self:GetCaster():GetAbsOrigin()
		local new_direction = RotatePosition(Vector(0,0,0), QAngle(0, 30, 0), dir)
		CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_chaos_meteor_lua_thinker", kv, self:GetCaster():GetAbsOrigin() + new_direction, self:GetCaster():GetTeamNumber(), false)
		local new_direction2 = RotatePosition(Vector(0,0,0), QAngle(0, -30, 0), dir)
		CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_chaos_meteor_lua_thinker", kv, self:GetCaster():GetAbsOrigin() + new_direction2, self:GetCaster():GetTeamNumber(), false)
	end
    CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_chaos_meteor_lua_thinker", kv, self:GetCaster():GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_chaos_meteor_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_chaos_meteor_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_chaos_meteor_lua")
	local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_chaos_meteor_lua_cast_cd")
    if #custom_cd > 0 then
        kv.travel_distance = 100
        kv.main_damage = 50
        kv.burn_dps = 2
    end
	local direction = (self:GetCursorPosition() - self.remenant:GetAbsOrigin()):Normalized()
	local end_point = self.remenant:GetAbsOrigin() + direction * self:GetCastRange(nil, nil)
	if self:GetCaster():FindAbilityByName("special_bonus_unique_invoker_additional_chaos_meteors"):GetLevel() > 0 then
		local dir = end_point - self.remenant:GetAbsOrigin()
		local new_direction = RotatePosition(Vector(0,0,0), QAngle(0, 30, 0), dir)
		CreateModifierThinker(self.remenant, self, "modifier_invoker_chaos_meteor_lua_thinker", kv, self.remenant:GetAbsOrigin() + new_direction, self:GetCaster():GetTeamNumber(), false)
		local new_direction2 = RotatePosition(Vector(0,0,0), QAngle(0, -30, 0), dir)
		CreateModifierThinker(self.remenant, self, "modifier_invoker_chaos_meteor_lua_thinker", kv, self.remenant:GetAbsOrigin() + new_direction2, self:GetCaster():GetTeamNumber(), false)
	end
    CreateModifierThinker(self.remenant, self, "modifier_invoker_chaos_meteor_lua_thinker", kv, end_point, self:GetCaster():GetTeamNumber(), false)
end

modifier_invoker_chaos_meteor_lua_thinker = class({})

function modifier_invoker_chaos_meteor_lua_thinker:IsHidden()
	return true
end

function modifier_invoker_chaos_meteor_lua_thinker:OnCreated( kv )
	if IsServer() then
		self.caster_origin = self:GetCaster():GetOrigin()
		self.parent_origin = self:GetParent():GetOrigin()
		self.direction = self.parent_origin - self.caster_origin
		if self.direction == Vector(0,0,0) then
			self.direction = self:GetCaster():GetForwardVector()
		end
		self.direction.z = 0
		self.direction = self.direction:Normalized()

		self.delay = kv.land_time
		self.radius = kv.area_of_effect
		self.distance = kv.travel_distance
		self.speed = kv.travel_speed
		self.vision = kv.vision_distance
		self.vision_duration = kv.end_vision_duration
		
		self.interval = kv.damage_interval
		self.duration = kv.burn_duration
		local damage = kv.main_damage
        self.burn_dps = kv.burn_dps

		-- variables
		self.fallen = false
		self.damageTable = {
			-- victim = target,
			attacker = self:GetCaster(),
			damage = damage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = self:GetAbility(), --Optional.
		}

		-- vision
		self:GetParent():SetDayTimeVisionRange( self.vision )
		self:GetParent():SetNightTimeVisionRange( self.vision )

		-- Start interval
		self:StartIntervalThink( self.delay )

		-- play effects
		self:PlayEffects1()
	end
end

function modifier_invoker_chaos_meteor_lua_thinker:OnDestroy( kv )
	if IsServer() then
		AddFOWViewer( self:GetCaster():GetTeamNumber(), self:GetParent():GetOrigin(), self.vision, self.vision_duration, false)

		StopSoundOn( "Hero_Invoker.ChaosMeteor.Loop", self:GetParent() )
		-- EmitSoundOnLocationWithCaster( self:GetParent():GetOrigin(), "Hero_Invoker.ChaosMeteor.Destroy", self:GetCaster() )
	end
end

function modifier_invoker_chaos_meteor_lua_thinker:OnIntervalThink()
	if not self.fallen then
		self.fallen = true
		self:StartIntervalThink( self.interval )
		self:Burn()
		
		self:PlayEffects2()
	else
		self:Move_Burn()
	end
end

function modifier_invoker_chaos_meteor_lua_thinker:Burn()
	local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(),self:GetParent():GetOrigin(),nil,self.radius,DOTA_UNIT_TARGET_TEAM_ENEMY,DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,0,0,false)

	for _,enemy in pairs(enemies) do
		-- apply damage
		self.damageTable.victim = enemy
		ApplyDamage( self.damageTable )
		enemy:AddNewModifier(self:GetCaster(),self:GetAbility(),"modifier_invoker_chaos_meteor_lua_burn",{ duration = self.duration, damage = self.burn_dps })
	end
end

function modifier_invoker_chaos_meteor_lua_thinker:Move_Burn()
	local parent = self:GetParent()
	local target = self.direction*self.speed*self.interval
	parent:SetOrigin( parent:GetOrigin() + target )
	self:Burn()
	if (parent:GetOrigin() - self.parent_origin + target):Length2D()>self.distance then
		self:Destroy()
		return
	end
end

function modifier_invoker_chaos_meteor_lua_thinker:PlayEffects1()
	local height = 1000
	local height_target = -0

	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_invoker/invoker_chaos_meteor_fly.vpcf", PATTACH_WORLDORIGIN, nil )
	ParticleManager:SetParticleControl( effect_cast, 0, self.caster_origin + Vector( 0, 0, height ) )
	ParticleManager:SetParticleControl( effect_cast, 1, self.parent_origin + Vector( 0, 0, height_target) )
	ParticleManager:SetParticleControl( effect_cast, 2, Vector( self.delay, 0, 0 ) )
	ParticleManager:SetParticleControl( effect_cast, 4, Vector( _G.OrbController.caster:GetHeroFacetID() == 5 and 1 or 0, 0, 0 ) )
	ParticleManager:ReleaseParticleIndex( effect_cast )

	EmitSoundOnLocationWithCaster( self.caster_origin, "Hero_Invoker.ChaosMeteor.Cast", self:GetCaster() )
	EmitSoundOn( "Hero_Invoker.ChaosMeteor.Loop", self:GetParent() )
end

function modifier_invoker_chaos_meteor_lua_thinker:PlayEffects2()
	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_invoker/invoker_chaos_meteor.vpcf", PATTACH_WORLDORIGIN, nil )
	ParticleManager:SetParticleControl( effect_cast, 0, self.parent_origin )
	ParticleManager:SetParticleControlForward( effect_cast, 0, self.direction )
	ParticleManager:SetParticleControl( effect_cast, 1, self.direction * self.speed )
	ParticleManager:SetParticleControl( effect_cast, 4, Vector( _G.OrbController.caster:GetHeroFacetID() == 5 and 1 or 0, 0, 0 ) )
	self:AddParticle(effect_cast,false,false,-1,false,false)

	EmitSoundOnLocationWithCaster( self.parent_origin, "Hero_Invoker.ChaosMeteor.Impact", self:GetCaster() )
end


modifier_invoker_chaos_meteor_lua_burn = class({})

function modifier_invoker_chaos_meteor_lua_burn:GetTexture()
	return "invoker_chaos_meteor"
end

function modifier_invoker_chaos_meteor_lua_burn:IsHidden()
	return false
end

function modifier_invoker_chaos_meteor_lua_burn:IsDebuff()
	return true
end

function modifier_invoker_chaos_meteor_lua_burn:IsStunDebuff()
	return false
end

function modifier_invoker_chaos_meteor_lua_burn:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE 
end

function modifier_invoker_chaos_meteor_lua_burn:IsPurgable()
	return true
end

function modifier_invoker_chaos_meteor_lua_burn:OnCreated( kv )
	if IsServer() then
		-- references
		local damage = kv.damage
		local delay = 1
		self.damageTable = {
			victim = self:GetParent(),
			attacker = self:GetCaster(),
			damage = damage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = self:GetAbility()
		}
		self:StartIntervalThink( delay )
	end
end

function modifier_invoker_chaos_meteor_lua_burn:OnIntervalThink()
	ApplyDamage( self.damageTable )
	EmitSoundOn( "Hero_Invoker.ChaosMeteor.Damage", self:GetParent() )
end

function modifier_invoker_chaos_meteor_lua_burn:GetEffectName()
	return "particles/units/heroes/hero_invoker/invoker_chaos_meteor_burn_debuff.vpcf"
end

function modifier_invoker_chaos_meteor_lua_burn:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end