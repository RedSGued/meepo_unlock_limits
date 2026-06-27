LinkLuaModifier( "modifier_pangolier_gyroshell_lua", "heroes/pangolier/pangolier_gyroshell_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_pangolier_gyroshell_lua_stun", "heroes/pangolier/pangolier_gyroshell_lua.lua", LUA_MODIFIER_MOTION_NONE )

pangolier_gyroshell_stop_lua = class({})

function pangolier_gyroshell_stop_lua:Precache(context)
	PrecacheModel("models/heroes/pangolier/pangolier_gyroshell2.vmdl", context)
end

function pangolier_gyroshell_stop_lua:Spawn()
	if not IsServer() then return end
	self:SetLevel(1)
end

function pangolier_gyroshell_stop_lua:IsHiddenWhenStolen() return true end
function pangolier_gyroshell_stop_lua:IsStealable() return true end
function pangolier_gyroshell_stop_lua:IsNetherWardStealable() return false end
function pangolier_gyroshell_stop_lua:GetAssociatedPrimaryAbilities()	return "pangolier_gyroshell_lua" end

function pangolier_gyroshell_stop_lua:OnSpellStart()
	self:GetCaster():RemoveModifierByName("modifier_pangolier_gyroshell_lua")
end

pangolier_gyroshell_lua = class({})

function pangolier_gyroshell_lua:IsHiddenWhenStolen() return false end
function pangolier_gyroshell_lua:IsStealable() return true end
function pangolier_gyroshell_lua:IsNetherWardStealable() return false end
function pangolier_gyroshell_lua:GetAssociatedSecondaryAbilities()	return "pangolier_gyroshell_stop_lua" end

function pangolier_gyroshell_lua:OnAbilityPhaseStart()
	EmitSoundOnLocationWithCaster(self:GetCaster():GetAbsOrigin(), "Hero_Pangolier.Gyroshell.Cast", self:GetCaster())
	self.cast_effect = ParticleManager:CreateParticle("particles/units/heroes/hero_pangolier/pangolier_gyroshell_cast.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(self.cast_effect, 0, self:GetCaster():GetAbsOrigin())
	ParticleManager:SetParticleControl(self.cast_effect, 3, self:GetCaster():GetAbsOrigin())
	ParticleManager:SetParticleControl(self.cast_effect, 5, self:GetCaster():GetAbsOrigin())
	return true
end

function pangolier_gyroshell_lua:OnAbilityPhaseInterrupted()
	ParticleManager:DestroyParticle(self.cast_effect, true)
	ParticleManager:ReleaseParticleIndex(self.cast_effect)
end

function pangolier_gyroshell_lua:OnSpellStart()
	ParticleManager:DestroyParticle(self.cast_effect, true)
	ParticleManager:ReleaseParticleIndex(self.cast_effect)
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_pangolier_gyroshell_lua", {duration = self:GetSpecialValueFor("duration")})
end

modifier_pangolier_gyroshell_lua = class({})
function modifier_pangolier_gyroshell_lua:IsHidden() return false end
function modifier_pangolier_gyroshell_lua:IsDebuff() return false end
function modifier_pangolier_gyroshell_lua:IsPurgable() return false end
function modifier_pangolier_gyroshell_lua:IsPurgeException() return false end
function modifier_pangolier_gyroshell_lua:IsStunDebuff() return false end
function modifier_pangolier_gyroshell_lua:RemoveOnDeath() return true end
function modifier_pangolier_gyroshell_lua:DestroyOnExpire() return true end

function modifier_pangolier_gyroshell_lua:OnCreated()
	if not IsServer() then return end
    MeepoBossMode:AddedOrdersModifier(self)
	self.boosted_turn = false

	--отключаем возможность атаки
	self:GetCaster():AttackNoEarlierThan(GameRules:GetGameTime() + self:GetDuration(), 0)

	self.target_angle = self:GetParent():GetAnglesAsVector().y
	self.current_angle = self.target_angle

	self:GetCaster():SwapAbilities("pangolier_gyroshell_lua", "pangolier_gyroshell_stop_lua", false, true)

	self.gesture = ACT_DOTA_CAST_ABILITY_4
	self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_4)

	--обновляем перезарядку прыжка
	local abi = self:GetCaster():FindAbilityByName("pangolier_shield_crash_lua")
	if abi and abi:GetCooldownTimeRemaining() > abi:GetCooldown(abi:GetLevel()) then
		abi:EndCooldown()
		abi:StartCooldown(abi:GetCooldown(abi:GetLevel()))
	end

	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_pangolier/pangolier_gyroshell.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	self:AddParticle(pcf, false, false, -1, false, false)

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

	EmitSoundOn("Hero_Pangolier.Gyroshell.Loop", self:GetCaster())
	EmitSoundOn("Hero_Pangolier.Gyroshell.Layer", self:GetCaster())
	self:StartIntervalThink(self.tick_interval)
end

function modifier_pangolier_gyroshell_lua:OnDestroy()
	if not IsServer() then return end
	--возвращаем возможность атаки
	self:GetCaster():AttackNoEarlierThan(GameRules:GetGameTime(), 0)
	StopSoundOn("Hero_Pangolier.Gyroshell.Loop", self:GetCaster())
	StopSoundOn("Hero_Pangolier.Gyroshell.Layer", self:GetCaster())
	EmitSoundOn("Hero_Pangolier.Gyroshell.Stop", self:GetCaster())
	self:GetCaster():RemoveGesture(ACT_DOTA_FLAIL)
	self:GetCaster():SwapAbilities("pangolier_gyroshell_lua", "pangolier_gyroshell_stop_lua", true, false)
	FindClearSpaceForUnit(self:GetCaster(), self:GetCaster():GetAbsOrigin(), false)
end

function modifier_pangolier_gyroshell_lua:OnIntervalThink()
	--логика столкновения
	if not self:GetParent():HasModifier("modifier_pangolier_shield_crash_lua_motion") then
		local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self.hit_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _,unit in pairs(units) do
			if not unit:HasModifier("modifier_pangolier_gyroshell_lua_stun") then
				unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_pangolier_gyroshell_lua_stun", {duration = self.stun_duration + self.bounce_duration})
			end
		end
	end
	--в оцепенении можем поворачиваться, но не двигаемся вперед
	if self:GetCaster():IsStunned() or self:GetCaster():GetForceAttackTarget() then
		if self.gesture == ACT_DOTA_CAST_ABILITY_4 then
			self:GetCaster():RemoveGesture(ACT_DOTA_CAST_ABILITY_4)
			self:GetCaster():StartGesture(ACT_DOTA_IDLE)
		end
		if self:GetCaster():IsRooted() then
			self:TurnLogic( self.tick_interval )
		end
		return
	end
	if self.gesture == ACT_DOTA_IDLE then
		self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_4)
		self:GetCaster():RemoveGesture(ACT_DOTA_IDLE)
	end

	--если действие модификатора закончится раньше прыжка, продлеваем его
	local m = self:GetParent():FindModifierByName("modifier_pangolier_shield_crash_lua_motion")
	if m then
		if self:GetRemainingTime() < m:GetRemainingTime() then
			self:SetDuration(m:GetRemainingTime(), true)
		end
	end
	--если ударяемся включаем увеливенную скорость поворота
	if self:GetCaster():HasModifier("modifier_pangolier_gyroshell_ricochet") then
		self.boosted_turn = true
		return
	end
	--выключаем увеличенную скрость поворота после рикошета
	if self.boosted_turn then
		self.boosted_turn = false
		self:GetCaster():RemoveGesture(ACT_DOTA_FLAIL)
		-- return
	end
	self:TurnLogic( self.tick_interval )
	local new_location = self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector() * self.forward_move_speed * self.tick_interval

	--двигаемся вперед или активируем логику отскока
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

function modifier_pangolier_gyroshell_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_MODEL_CHANGE,
		MODIFIER_PROPERTY_DISABLE_TURNING,
		MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE,
	}
end

function modifier_pangolier_gyroshell_lua:GetModifierDisableTurning()
	return 1
end

function modifier_pangolier_gyroshell_lua:GetModifierMoveSpeed_Absolute()
	return 1
end

function modifier_pangolier_gyroshell_lua:GetModifierMagicalResistanceBonus()
	return self.magic_resistance
end

function modifier_pangolier_gyroshell_lua:OnOrder( data )
	if data.unit~=self:GetParent() then return end
	if data.order_type==DOTA_UNIT_ORDER_MOVE_TO_POSITION or data.order_type==DOTA_UNIT_ORDER_MOVE_TO_DIRECTION then
		self:SetDirection( data.new_pos )
	elseif data.order_type==DOTA_UNIT_ORDER_MOVE_TO_TARGET or data.order_type==DOTA_UNIT_ORDER_ATTACK_TARGET then
		self:SetDirection( data.target:GetOrigin() )
	end	
end

function modifier_pangolier_gyroshell_lua:GetStatusEffectName()
	return "particles/status_fx/status_effect_pangolier_gyroshell.vpcf"
end

function modifier_pangolier_gyroshell_lua:StatusEffectPriority()
	return 10
end

function modifier_pangolier_gyroshell_lua:GetModifierModelChange()
	return "models/heroes/pangolier/pangolier_gyroshell2.vmdl"
end

function modifier_pangolier_gyroshell_lua:SetDirection( location )
	local dir = ((location-self:GetParent():GetOrigin())*Vector(1,1,0)):Normalized()
	self.target_angle = VectorToAngles( dir ).y
	self.face_target = false
end

function modifier_pangolier_gyroshell_lua:TurnLogic( dt )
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

modifier_pangolier_gyroshell_lua_stun = class({})
function modifier_pangolier_gyroshell_lua_stun:IsHidden() return false end
function modifier_pangolier_gyroshell_lua_stun:IsDebuff() return true end
function modifier_pangolier_gyroshell_lua_stun:IsPurgable() return false end
function modifier_pangolier_gyroshell_lua_stun:IsPurgeException() return true end
function modifier_pangolier_gyroshell_lua_stun:IsStunDebuff() return false end
function modifier_pangolier_gyroshell_lua_stun:RemoveOnDeath() return true end
function modifier_pangolier_gyroshell_lua_stun:DestroyOnExpire() return true end

function modifier_pangolier_gyroshell_lua_stun:OnCreated()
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

function modifier_pangolier_gyroshell_lua_stun:OnDestroy()
	if not IsServer() then return end
	FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
end

function modifier_pangolier_gyroshell_lua_stun:CheckState()
	return {
		[MODIFIER_STATE_STUNNED] = true
	}
end