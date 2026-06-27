LinkLuaModifier( "modifier_pangolier_rollup_lua", "heroes/pangolier/pangolier_rollup_lua.lua", LUA_MODIFIER_MOTION_NONE )

pangolier_rollup_stop_lua = class({})

function pangolier_rollup_stop_lua:Spawn()
	if not IsServer() then return end
	self:SetLevel(1)
end

function pangolier_rollup_stop_lua:IsHiddenWhenStolen() return true end
function pangolier_rollup_stop_lua:IsStealable() return true end
function pangolier_rollup_stop_lua:IsNetherWardStealable() return false end
function pangolier_rollup_stop_lua:GetAssociatedPrimaryAbilities()	return "pangolier_rollup_lua" end

function pangolier_rollup_stop_lua:OnSpellStart()
	self:GetCaster():RemoveModifierByName("modifier_pangolier_rollup_lua")
end

pangolier_rollup_lua = class({})

function pangolier_rollup_lua:IsHiddenWhenStolen() return false end
function pangolier_rollup_lua:IsStealable() return true end
function pangolier_rollup_lua:IsNetherWardStealable() return false end
function pangolier_rollup_lua:GetAssociatedSecondaryAbilities()	return "pangolier_rollup_stop_lua" end

function pangolier_rollup_lua:OnSpellStart()
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_pangolier_rollup_lua", {duration = self:GetSpecialValueFor("duration")})
end


modifier_pangolier_rollup_lua = class({})
function modifier_pangolier_rollup_lua:IsHidden() return false end
function modifier_pangolier_rollup_lua:IsDebuff() return false end
function modifier_pangolier_rollup_lua:IsPurgable() return false end
function modifier_pangolier_rollup_lua:IsPurgeException() return false end
function modifier_pangolier_rollup_lua:IsStunDebuff() return false end
function modifier_pangolier_rollup_lua:RemoveOnDeath() return true end
function modifier_pangolier_rollup_lua:DestroyOnExpire() return true end

function modifier_pangolier_rollup_lua:OnCreated()
	if not IsServer() then return end
    MeepoBossMode:AddedOrdersModifier(self)
	main_mod = self:GetCaster():FindModifierByName("modifier_pangolier_gyroshell_lua")
	if main_mod then
		self.main_ability = self:GetCaster():FindAbilityByName("pangolier_gyroshell_lua")
		self.remainig_time = main_mod:GetRemainingTime()
		main_mod:Destroy()
	end
	self.boosted_turn = false
	self.should_move = false
	self.move_remainig_time = 0
	
	self:GetCaster():AttackNoEarlierThan(GameRules:GetGameTime() + self:GetDuration(), 0)

	self.target_angle = self:GetParent():GetAnglesAsVector().y
	self.current_angle = self.target_angle

	local abi = self:GetCaster():FindAbilityByName("pangolier_shield_crash_lua")
	if abi and abi:GetCooldownTimeRemaining() > abi:GetCooldown(abi:GetLevel()) then
		abi:EndCooldown()
		abi:StartCooldown(abi:GetCooldown(abi:GetLevel()))
	end
	
	self:GetCaster():SwapAbilities("pangolier_rollup_lua", "pangolier_rollup_stop_lua", false, true)

	self:GetCaster():StartGesture(ACT_DOTA_IDLE)

	self.tick_interval = self:GetAbility():GetSpecialValueFor("tick_interval")
	self.forward_move_speed = self:GetAbility():GetSpecialValueFor("forward_move_speed")
	self.turn_rate_boosted = self:GetAbility():GetSpecialValueFor("turn_rate_boosted")
	self.turn_rate = self:GetAbility():GetSpecialValueFor("turn_rate")
	self.radius = self:GetAbility():GetSpecialValueFor("radius")
	self.hit_radius = self:GetAbility():GetSpecialValueFor("hit_radius")
	self.bounce_duration = self:GetAbility():GetSpecialValueFor("bounce_duration")
	self.stun_duration = self:GetAbility():GetSpecialValueFor("stun_duration")
	self.knockback_radius = self:GetAbility():GetSpecialValueFor("knockback_radius")
	self.jump_recover_time = self:GetAbility():GetSpecialValueFor("jump_recover_time")
	self.magic_resistance = self:GetAbility():GetSpecialValueFor("magic_resistance")

	-- EmitSoundOn("Hero_Pangolier.Gyroshell.Loop", self:GetCaster())
	-- EmitSoundOn("Hero_Pangolier.Gyroshell.Layer", self:GetCaster())
	self:StartIntervalThink(self.tick_interval)
end

function modifier_pangolier_rollup_lua:OnDestroy()
	if not IsServer() then return end
	self:GetCaster():AttackNoEarlierThan(GameRules:GetGameTime(), 0)
	-- StopSoundOn("Hero_Pangolier.Gyroshell.Loop", self:GetCaster())
	-- StopSoundOn("Hero_Pangolier.Gyroshell.Layer", self:GetCaster())
	if not self.remainig_time then
		EmitSoundOn("Hero_Pangolier.Gyroshell.Stop", self:GetCaster())
	else
		self:GetCaster():AddNewModifier(self:GetCaster(), self.main_ability, "modifier_pangolier_gyroshell_lua", {duration = self.remainig_time})
	end
	self:GetCaster():RemoveGesture(ACT_DOTA_FLAIL)
	self:GetCaster():RemoveGesture(ACT_DOTA_IDLE)
	self:GetCaster():RemoveGesture(ACT_DOTA_CAST_ABILITY_4)
	if self.pcf then
		ParticleManager:DestroyParticle(self.pcf, false)
		ParticleManager:ReleaseParticleIndex(self.pcf)
	end
	self:GetCaster():SwapAbilities("pangolier_rollup_lua", "pangolier_rollup_stop_lua", true, false)
	FindClearSpaceForUnit(self:GetCaster(), self:GetCaster():GetAbsOrigin(), false)
end

function modifier_pangolier_rollup_lua:OnIntervalThink()
	if self:GetCaster():IsStunned() or self:GetCaster():IsRooted() or self:GetCaster():GetForceAttackTarget() then
		return
	end
	local m = self:GetParent():FindModifierByName("modifier_pangolier_shield_crash_lua_motion")
	if m then
		if self:GetRemainingTime() < m:GetRemainingTime() then
			self:SetDuration(m:GetRemainingTime(), true)
		end
	end
	if not self:GetParent():HasModifier("modifier_pangolier_shield_crash_lua_motion") then
		local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self.hit_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _,unit in pairs(units) do
			if not unit:HasModifier("modifier_pangolier_rollup_lua_stun") then
				unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_pangolier_rollup_lua_stun", {duration = self.stun_duration + self.bounce_duration})
			end
		end
	end
	if self:GetCaster():HasModifier("modifier_pangolier_gyroshell_ricochet") then
		self.boosted_turn = true
		return
	end
	self:TurnLogic( self.tick_interval )
	if self.boosted_turn then
		self.boosted_turn = false
		self:GetCaster():RemoveGesture(ACT_DOTA_FLAIL)
		-- return
	end
	if not self.should_move then
		return
	end
	self.move_remainig_time = self.move_remainig_time - self.tick_interval
	if self.move_remainig_time <= 0 then
		if self.pcf then
			self:GetCaster():RemoveGesture(ACT_DOTA_CAST_ABILITY_4)
			self:GetCaster():StartGesture(ACT_DOTA_IDLE)
			ParticleManager:DestroyParticle(self.pcf, false)
			ParticleManager:ReleaseParticleIndex(self.pcf)
			self.pcf = nil
		end
		return
	end
	if not self.pcf then
		self.pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_pangolier/pangolier_gyroshell.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	end
	local new_location = self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector() * self.forward_move_speed * self.tick_interval

	if self:GetParent():HasModifier("modifier_pangolier_shield_crash_lua_motion") or GridNav:IsTraversable(new_location) then
		GridNav:DestroyTreesAroundPoint(self:GetCaster():GetAbsOrigin(), self.hit_radius, false)
		self:GetCaster():SetAbsOrigin(new_location)
	else
		EmitSoundOn("Hero_Pangolier.Gyroshell.Carom", self:GetCaster())
		EmitSoundOn("Hero_Pangolier.Gyroshell.Layer", self:GetCaster())
		self:GetCaster():SetForwardVector(self:GetCaster():GetForwardVector() * (-1))
		self.current_angle = self:GetParent():GetAnglesAsVector().y
		self.target_angle = self.current_angle
		self:GetCaster():StartGesture(ACT_DOTA_FLAIL)
		local new_location = self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector() * self.forward_move_speed * self.tick_interval
		self:GetCaster():SetAbsOrigin(new_location)
		self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_pangolier_gyroshell_ricochet", {duration = 0.18})
	end
end

function modifier_pangolier_rollup_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_MODEL_CHANGE,
		MODIFIER_PROPERTY_DISABLE_TURNING,
		MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE,
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

function modifier_pangolier_rollup_lua:GetModifierDisableTurning()
	return 1
end

function modifier_pangolier_rollup_lua:GetModifierMoveSpeed_Absolute()
	if not IsServer() then return end
	return 1
end

function modifier_pangolier_rollup_lua:GetModifierMagicalResistanceBonus()
	return self.magic_resistance
end

function modifier_pangolier_rollup_lua:OnOrder( data )
	if data.unit~=self:GetParent() then return end
	if data.order_type==DOTA_UNIT_ORDER_MOVE_TO_POSITION or data.order_type==DOTA_UNIT_ORDER_MOVE_TO_DIRECTION then
		self:SetDirection( data.new_pos )
	elseif data.order_type==DOTA_UNIT_ORDER_MOVE_TO_TARGET or data.order_type==DOTA_UNIT_ORDER_ATTACK_TARGET then
		self:SetDirection( data.target:GetOrigin() )
	end	
end

function modifier_pangolier_rollup_lua:CustomOnAttackLanded(data)
	if data.target == self:GetParent() then
		local dir = data.target:GetAbsOrigin() - data.attacker:GetAbsOrigin()
		dir.z = 0
		dir:Normalized()
		self:GetCaster():SetForwardVector(dir)
		-- self:GetParent():FaceTowards(data.target:GetOrigin())
		-- self:SetDirection( data.target:GetOrigin() )
		self.should_move = true
		self.move_remainig_time = 0.75
		self:GetCaster():RemoveGesture(ACT_DOTA_IDLE)
		self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_4)
	end
end

function modifier_pangolier_rollup_lua:GetStatusEffectName()
	return "particles/status_fx/status_effect_pangolier_gyroshell.vpcf"
end

function modifier_pangolier_rollup_lua:StatusEffectPriority()
	return 10
end

function modifier_pangolier_rollup_lua:GetModifierModelChange()
	return "models/heroes/pangolier/pangolier_gyroshell2.vmdl"
end

function modifier_pangolier_rollup_lua:SetDirection( location )
	local dir = ((location-self:GetParent():GetOrigin())*Vector(1,1,0)):Normalized()
	self.target_angle = VectorToAngles( dir ).y
	self.face_target = false
end

function modifier_pangolier_rollup_lua:TurnLogic( dt )
	if self.face_target then return end
	if self:GetCaster():HasModifier("modifier_pangolier_shield_crash_lua_check_double") then return end
	local angle_diff = AngleDiff( self.current_angle, self.target_angle )
	local turn_speed = self.turn_rate*dt
	if self.boosted_turn then
		turn_speed = self.turn_rate_boosted*dt
	end
	local sign = -1
	if angle_diff<0 then sign = 1 end
	if math.abs( angle_diff )<1.1*turn_speed then
		self.current_angle = self.target_angle
		self.face_target = true
	else
		self.current_angle = self.current_angle + sign*turn_speed
	end
	local angles = self:GetParent():GetAnglesAsVector()
	self:GetParent():SetLocalAngles( angles.x, self.current_angle, angles.z )
end

modifier_pangolier_rollup_lua_stun = class({})
function modifier_pangolier_rollup_lua_stun:IsHidden() return false end
function modifier_pangolier_rollup_lua_stun:IsDebuff() return true end
function modifier_pangolier_rollup_lua_stun:IsPurgable() return false end
function modifier_pangolier_rollup_lua_stun:IsPurgeException() return true end
function modifier_pangolier_rollup_lua_stun:IsStunDebuff() return false end
function modifier_pangolier_rollup_lua_stun:RemoveOnDeath() return true end
function modifier_pangolier_rollup_lua_stun:DestroyOnExpire() return true end

function modifier_pangolier_rollup_lua_stun:OnCreated()
	if not IsServer() then return end
	if self:GetParent():IsHero() then
		EmitSoundOn("Hero_Pangolier.Gyroshell.Stun", self:GetParent())
	else
		EmitSoundOn("Hero_Pangolier.Gyroshell.Stun.Creep", self:GetParent())
	end
	ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = self:GetCaster():GetAverageTrueAttackDamage(nil),
		damage_type = DAMAGE_TYPE_PHYSICAL,
		damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL,
		ability = self:GetAbility()
	})
	local direction = (self:GetParent():GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Normalized()
	self:GetParent():AddNewModifier(self:GetCaster(), self, "modifier_generic_arc_lua", {
		dir_x = direction.x,
		dir_y = direction.y,
		duration = self:GetAbility():GetSpecialValueFor( "bounce_duration" ),
		distance = self:GetAbility():GetSpecialValueFor( "knockback_radius" ),
		height = 150,
		fix_duration = true,
		activity = ACT_DOTA_FLAIL,
	})
end

function modifier_pangolier_rollup_lua_stun:OnDestroy()
	if not IsServer() then return end
	FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
end

function modifier_pangolier_rollup_lua_stun:CheckState()
	return {
		[MODIFIER_STATE_STUNNED] = true
	}
end

