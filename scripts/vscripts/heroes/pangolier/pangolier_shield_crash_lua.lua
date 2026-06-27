LinkLuaModifier( "modifier_pangolier_shield_crash_lua", "heroes/pangolier/pangolier_shield_crash_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_pangolier_shield_crash_lua_motion", "heroes/pangolier/pangolier_shield_crash_lua.lua", LUA_MODIFIER_MOTION_BOTH )
LinkLuaModifier( "modifier_pangolier_shield_crash_lua_check_double", "heroes/pangolier/pangolier_shield_crash_lua.lua", LUA_MODIFIER_MOTION_NONE )

pangolier_shield_crash_lua = class({})

function pangolier_shield_crash_lua:GetCooldown(iLevel)
	if self:GetCaster():HasModifier("modifier_pangolier_gyroshell_lua") or self:GetCaster():HasModifier("modifier_pangolier_rollup_lua") then
		return max(self:GetSpecialValueFor("shield_crash_cooldown") / self:GetCaster():GetCooldownReduction(), 3)
	end
	return self.BaseClass.GetCooldown(self, iLevel)
end

function pangolier_shield_crash_lua:GetManaCost(iLevel)
	if self:GetCaster():HasModifier("modifier_pangolier_shield_crash_lua_check_double") then
		return 0 
	end
	return self.BaseClass.GetManaCost(self, iLevel)
end

function pangolier_shield_crash_lua:OnSpellStart()
	local arc
	local direction = self:GetCaster():GetForwardVector()
	local radius = self:GetSpecialValueFor("radius")
	local can_double_jump = self:GetSpecialValueFor("can_double_jump") == 1
	--первое нажатие
	--если есть двойной прыжок аганим сработает только на первое нажатие
	if can_double_jump then
		if not self:GetCaster():HasModifier("modifier_pangolier_shield_crash_lua_check_double") then
			self:EndCooldown()
			self.bonus = self:GetSpecialValueFor("min_damage_increase_pct")
			if self:GetCaster():HasScepter() then
				local abi = self:GetCaster():FindAbilityByName("pangolier_swashbuckle_lua")
				if abi and abi:GetLevel() > 0 then
					local dir = self:GetCaster():GetForwardVector()
					for i = 1,4 do
						local direction = RotatePosition(Vector(0,0,0), QAngle(0,90 * i,0), dir)
						self:GetCaster():AddNewModifier(self:GetCaster(), abi, "modifier_pangolier_swashbuckle_lua_agh", {
							dir_x = direction.x,
							dir_y = direction.y,
							start_x = self:GetCaster():GetAbsOrigin().x,
							start_y = self:GetCaster():GetAbsOrigin().y,
							strikes = 2
						})
					end
				end
			end
		end
	--второе нажатие
	else
		--высчитываем бонус от аспекта
		local max_damage_increase_pct = self:GetSpecialValueFor("max_damage_increase_pct")
		local min_damage_increase_pct = self:GetSpecialValueFor("min_damage_increase_pct")
		self.double = true
		self.bonus = 0
		local mod = self:GetCaster():FindModifierByName("modifier_pangolier_shield_crash_lua_check_double")
		if mod then
			self.bonus = max_damage_increase_pct - min_damage_increase_pct
			self.bonus = self.bonus * min(mod:GetElapsedTime() / mod:GetDuration(), 1) + min_damage_increase_pct
		end
		--если нет аспекта применяем аганим
		if not mod then
			if self:GetCaster():HasScepter() then
				local abi = self:GetCaster():FindAbilityByName("pangolier_swashbuckle_lua")
				if abi and abi:GetLevel() > 0 then
					local dir = self:GetCaster():GetForwardVector()
					for i = 1,4 do
						local direction = RotatePosition(Vector(0,0,0), QAngle(0,90 * i,0), dir)
						self:GetCaster():AddNewModifier(self:GetCaster(), abi, "modifier_pangolier_swashbuckle_lua_agh", {
							dir_x = direction.x,
							dir_y = direction.y,
							start_x = self:GetCaster():GetAbsOrigin().x,
							start_y = self:GetCaster():GetAbsOrigin().y,
							strikes = 2
						})
					end
				end
			end
		end
		self:GetCaster():RemoveModifierByName("modifier_pangolier_shield_crash_lua_check_double")
	end

	--в шарике логика прыжка меняется
	if not self:GetCaster():HasModifier("modifier_pangolier_gyroshell_lua") and not self:GetCaster():HasModifier("modifier_pangolier_rollup_lua") then
		arc = self:GetCaster():AddNewModifier(self:GetCaster(),self,"modifier_pangolier_shield_crash_lua_motion",{
			dir_x = direction.x,
			dir_y = direction.y,
			duration = self:GetSpecialValueFor( "jump_duration" ),
			distance = self:GetSpecialValueFor( "jump_horizontal_distance" ),
			height = self:GetSpecialValueFor( "jump_height" ),
			start_offset = self:GetCaster():GetAbsOrigin().z,
			-- end_offset = GetGroundHeight(self:GetCaster():GetAbsOrigin() + direction * self:GetSpecialValueFor( "jump_horizontal_distance" ), self:GetCaster()),
			fix_duration = true,
			isStun = true,
			isForward = true,
			activity = ACT_DOTA_CAST_ABILITY_2,
		})

	else
		self:GetCaster():StartGesture(ACT_DOTA_OVERRIDE_ABILITY_2)
		arc = self:GetCaster():AddNewModifier(self:GetCaster(),self,"modifier_pangolier_shield_crash_lua_motion",{
			-- dir_x = direction.x,
			-- dir_y = direction.y,
			duration = self:GetSpecialValueFor( "jump_duration_gyroshell" ),
			distance = 0,
			height = self:GetSpecialValueFor( "jump_height" ),
			start_offset = self:GetCaster():GetAbsOrigin().z - GetGroundHeight(self:GetCaster():GetAbsOrigin(), self:GetCaster()),
			-- end_offset = GetGroundHeight(self:GetCaster():GetAbsOrigin() + direction * self:GetSpecialValueFor( "jump_horizontal_distance" ), self:GetCaster()),
			fix_duration = true,
			-- isStun = true,
			isForward = true,
			-- activity = ACT_DOTA_OVERRIDE_ABILITY_2,
		})
		local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_pangolier/pangolier_gyroshell_jump_trail.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
		arc:AddParticle(effect_cast, false, false, -1, false, false)
	end
	--логика аспекта
	if can_double_jump then
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_pangolier_shield_crash_lua_check_double", {duration = self:GetSpecialValueFor( "jump_duration" )})
	end

	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_pangolier/pangolier_tailthump_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
	arc:AddParticle(effect_cast, false, false, -1, false, false)
	EmitSoundOn( "Hero_Pangolier.TailThump.Cast", self:GetCaster() )

	arc:SetEndCallback(function( interrupted )
		self:GetCaster():RemoveGesture(ACT_DOTA_OVERRIDE_ABILITY_2)
		if interrupted then return end
		local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_pangolier/pangolier_tailthump.vpcf", PATTACH_WORLDORIGIN, self:GetCaster() )
		ParticleManager:SetParticleControl( effect_cast, 0, self:GetCaster():GetOrigin() )
		ParticleManager:SetParticleControl( effect_cast, 1, Vector(radius,radius,radius) )
		ParticleManager:ReleaseParticleIndex( effect_cast )
		EmitSoundOn( "Hero_Pangolier.TailThump", self:GetCaster() )

		--наносим урон и считаем сколько героев мы задели
		local damage = (self.bonus / 100 + 1) * self:GetSpecialValueFor("damage")
		local hero_hitted = 0
		local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _,unit in pairs(units) do
			ApplyDamage({
				victim = unit,
				attacker = self:GetCaster(),
				damage = damage,
				damage_type = DAMAGE_TYPE_PHYSICAL,
				damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL,
				ability = self
			})
			local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_pangolier/pangolier_tailthump_shield_impact.vpcf", PATTACH_ABSORIGIN, unit )
			ParticleManager:ReleaseParticleIndex( effect_cast )
			if unit:IsRealHero() then
				hero_hitted = hero_hitted + 1
			end
		end

		--щит идет за каждого героя
		if hero_hitted > 0 then
			local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_pangolier/pangolier_tailthump_hero.vpcf", PATTACH_WORLDORIGIN, self:GetCaster() )
			ParticleManager:SetParticleControl( effect_cast, 0, self:GetCaster():GetOrigin() )
			ParticleManager:ReleaseParticleIndex( effect_cast )
		
			EmitSoundOn( "Hero_Pangolier.TailThump.Shield", self:GetCaster() )
			local duration = self:GetSpecialValueFor("duration")
			local mod = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_pangolier_shield_crash_lua", {duration = duration, hero_hitted = hero_hitted, bonus = self.bonus})
		end
	end)
end

modifier_pangolier_shield_crash_lua_check_double = class({})
function modifier_pangolier_shield_crash_lua_check_double:IsHidden() return true end
function modifier_pangolier_shield_crash_lua_check_double:IsDebuff() return false end
function modifier_pangolier_shield_crash_lua_check_double:IsPurgable() return false end
function modifier_pangolier_shield_crash_lua_check_double:IsPurgeException() return false end
function modifier_pangolier_shield_crash_lua_check_double:IsStunDebuff() return false end
function modifier_pangolier_shield_crash_lua_check_double:RemoveOnDeath() return false end
function modifier_pangolier_shield_crash_lua_check_double:DestroyOnExpire() return true end

function modifier_pangolier_shield_crash_lua_check_double:OnDestroy()
	if not IsServer() then return end
	self:GetAbility():UseResources(false, false, false, true)
end

modifier_pangolier_shield_crash_lua = class({})
function modifier_pangolier_shield_crash_lua:IsHidden() return false end
function modifier_pangolier_shield_crash_lua:IsDebuff() return false end
function modifier_pangolier_shield_crash_lua:IsPurgable() return true end
function modifier_pangolier_shield_crash_lua:IsPurgeException() return false end
function modifier_pangolier_shield_crash_lua:IsStunDebuff() return false end
function modifier_pangolier_shield_crash_lua:RemoveOnDeath() return true end
function modifier_pangolier_shield_crash_lua:DestroyOnExpire() return true end

function modifier_pangolier_shield_crash_lua:OnCreated(data)
    if not IsServer() then
        return
    end
    self.barrier_max = (self:GetAbility():GetSpecialValueFor("hero_shield") * data.hero_hitted * (data.bonus / 100 + 1))
    self.barrier_block = (self:GetAbility():GetSpecialValueFor("hero_shield") * data.hero_hitted * (data.bonus / 100 + 1))
    self:SetHasCustomTransmitterData( true )
    self:SendBuffRefreshToClients()
end

function modifier_pangolier_shield_crash_lua:OnRefresh(data)
	if not IsServer() then return end
	self.barrier_max = self.barrier_max + (self:GetAbility():GetSpecialValueFor("hero_shield") * data.hero_hitted * (data.bonus / 100 + 1))
	self.barrier_block = self.barrier_block + (self:GetAbility():GetSpecialValueFor("hero_shield") * data.hero_hitted * (data.bonus / 100 + 1))
end

function modifier_pangolier_shield_crash_lua:AddCustomTransmitterData()
    return {
        barrier_max = self.barrier_max,
        barrier_block = self.barrier_block,
    }
end

function modifier_pangolier_shield_crash_lua:HandleCustomTransmitterData( data )
    self.barrier_max = data.barrier_max
    self.barrier_block = data.barrier_block
end

function modifier_pangolier_shield_crash_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT
	}
end

function modifier_pangolier_shield_crash_lua:GetModifierIncomingDamageConstant(keys)
	if IsClient() then
		if keys.report_max then
			return self.barrier_max
		else
			return self.barrier_block
		end
	end
	if keys.damage_type == DAMAGE_TYPE_MAGICAL then
		if keys.original_damage >= self.barrier_block then
			self:Destroy()
            return self.barrier_block * (-1)
		else
			self.barrier_block = self.barrier_block - keys.original_damage
            self:SendBuffRefreshToClients()
			return keys.original_damage * (-1)
		end
	end
end













modifier_pangolier_shield_crash_lua_motion = class({})

--------------------------------------------------------------------------------
-- Classifications
function modifier_pangolier_shield_crash_lua_motion:IsHidden()
	return true
end

function modifier_pangolier_shield_crash_lua_motion:IsDebuff()
	return false
end

function modifier_pangolier_shield_crash_lua_motion:IsStunDebuff()
	return false
end

function modifier_pangolier_shield_crash_lua_motion:IsPurgable()
	return true
end

-- function modifier_pangolier_shield_crash_lua_motion:GetAttributes()
-- 	return MODIFIER_ATTRIBUTE_MULTIPLE
-- end

--------------------------------------------------------------------------------
-- Initializations
function modifier_pangolier_shield_crash_lua_motion:OnCreated( kv )
	if not IsServer() then return end
	self.interrupted = false
	self:SetJumpParameters( kv )
	self:Jump()
end

function modifier_pangolier_shield_crash_lua_motion:OnRefresh( kv )
	self:OnCreated( kv )
end

function modifier_pangolier_shield_crash_lua_motion:OnRemoved()
end

function modifier_pangolier_shield_crash_lua_motion:OnDestroy()
	if not IsServer() then return end

	-- preserve height
	local pos = self:GetParent():GetOrigin()

	self:GetParent():RemoveHorizontalMotionController( self )
	self:GetParent():RemoveVerticalMotionController( self )

	-- preserve height if has end offset
	if self.end_offset~=0 then
		self:GetParent():SetOrigin( pos )
	end

	if self.endCallback then
		self.endCallback( self.interrupted )
	end
end

--------------------------------------------------------------------------------
-- Modifier Effects
function modifier_pangolier_shield_crash_lua_motion:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_DISABLE_TURNING,
	}
	if self:GetStackCount()>0 then
		table.insert( funcs, MODIFIER_PROPERTY_OVERRIDE_ANIMATION )
	end

	return funcs
end

function modifier_pangolier_shield_crash_lua_motion:GetModifierDisableTurning()
	if not self.isForward then return end
	return 1
end
function modifier_pangolier_shield_crash_lua_motion:GetOverrideAnimation()
	return self:GetStackCount()
end
--------------------------------------------------------------------------------
-- Status Effects
function modifier_pangolier_shield_crash_lua_motion:CheckState()
	local state = {
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true
	}
	if self.isStun then
		state[MODIFIER_STATE_STUNNED] = true
	end
	if self.isRestricted then
		state[MODIFIER_STATE_COMMAND_RESTRICTED] = true
	end
	return state
end

--------------------------------------------------------------------------------
-- Motion Effects
function modifier_pangolier_shield_crash_lua_motion:UpdateHorizontalMotion( me, dt )
    if self.fix_duration and self:GetElapsedTime()>=self.duration then return end

    if self.target and not self.target:IsNull() and self.target:IsAlive() then
        self.direction = (self.target:GetOrigin() - self:GetParent():GetOrigin()):Normalized()
        local distance = (self.target:GetOrigin() - self:GetParent():GetOrigin()):Length2D()
        
		local original_distance = self:GetElapsedTime()/self.duration * self.distance
		local expected_speed
		if self:GetElapsedTime()>=self.duration then
			expected_speed = self.speed
		else
			expected_speed = distance/(self.duration-self:GetElapsedTime())
		end
	
		if self.speed<expected_speed then
			self.speed = math.min(self.speed + 100, 3000)
		elseif self.speed>expected_speed then
			self.speed = math.max(self.speed - 100, 0)
		end
    end

    local pos = me:GetOrigin() + self.direction * self.speed * dt
    me:SetOrigin( pos )
end

function modifier_pangolier_shield_crash_lua_motion:UpdateVerticalMotion( me, dt )
	if self.fix_duration and self:GetElapsedTime()>=self.duration then return end

	local pos = me:GetOrigin()
	local time = self:GetElapsedTime()

	-- set relative position
	local height = pos.z
	local speed = self:GetVerticalSpeed( time )
	pos.z = height + speed * dt
	me:SetOrigin( pos )

	if not self.fix_duration then
		local ground = GetGroundHeight( pos, me ) + self.end_offset
		if pos.z <= ground then

			-- below ground, set height as ground then destroy
			pos.z = ground
			me:SetOrigin( pos )
			self:Destroy()
		end
	end
end

function modifier_pangolier_shield_crash_lua_motion:OnHorizontalMotionInterrupted()
	self.interrupted = true
	self:Destroy()
end

function modifier_pangolier_shield_crash_lua_motion:OnVerticalMotionInterrupted()
	self.interrupted = true
	self:Destroy()
end

--------------------------------------------------------------------------------
-- Motion Helper
function modifier_pangolier_shield_crash_lua_motion:SetJumpParameters( kv )
	

	-- load types
	self.fix_end = true
	self.fix_duration = true
	self.fix_height = true
	if kv.fix_end then
		self.fix_end = kv.fix_end==1
	end
	if kv.fix_duration then
		self.fix_duration = kv.fix_duration==1
	end
	if kv.fix_height then
		self.fix_height = kv.fix_height==1
	end

	-- load other types
	self.isStun = kv.isStun==1
	self.isRestricted = kv.isRestricted==1
	self.isForward = kv.isForward==1
	self.activity = kv.activity or 0
	self:SetStackCount( self.activity )

	-- load direction
	if kv.target_x and kv.target_y then
		local origin = self:GetParent():GetOrigin()
		local dir = Vector( kv.target_x, kv.target_y, 0 ) - origin
		dir.z = 0
		dir = dir:Normalized()
		self.direction = dir
	end
	if kv.dir_x and kv.dir_y then
		self.direction = Vector( kv.dir_x, kv.dir_y, 0 ):Normalized()
	end
	if not self.direction then
		self.direction = self:GetParent():GetForwardVector()
	end
	if kv.target then
		self.target = EntIndexToHScript( kv.target )
	end
	-- load horizontal data
	self.duration = kv.duration
	self.distance = kv.distance
	self.speed = kv.speed
	if not self.duration then
		self.duration = self.distance/self.speed
	end
	if not self.distance then
		if self.target then
			self.distance = (self.target:GetOrigin() - self:GetParent():GetOrigin()):Length2D()
		else
			self.distance = self.speed*self.duration
		end
		self.speed = self.speed or 0
	end
	if not self.speed then
		self.distance = self.distance or 0
		self.speed = self.distance/self.duration
	end

	-- load vertical data
	self.height = kv.height or 0
	self.start_offset = kv.start_offset or 0
	self.end_offset = kv.end_offset or 0

	-- calculate height positions
	local pos_start = self:GetParent():GetOrigin()
	local pos_end = pos_start + self.direction * self.distance
	local height_start = GetGroundHeight( pos_start, self:GetParent() ) + self.start_offset
	local height_end = GetGroundHeight( pos_end, self:GetParent() ) + self.end_offset
	local height_max

	-- determine jumping height if not fixed
	if not self.fix_height then
	
		-- ideal height is proportional to max distance
		self.height = math.min( self.height, self.distance/4 )
	end

	-- determine height max
	if self.fix_end then
		height_end = height_start
		height_max = height_start + self.height
	else
		-- calculate height
		local tempmin, tempmax = height_start, height_end
		if tempmin>tempmax then
			tempmin,tempmax = tempmax, tempmin
		end
		local delta = (tempmax-tempmin)*2/3

		height_max = tempmin + delta + self.height
	end

	-- set duration
	if not self.fix_duration then
		self:SetDuration( -1, false )
	else
		self:SetDuration( self.duration, true )
	end

	-- calculate arc
	self:InitVerticalArc( height_start, height_max, height_end, self.duration )
end

function modifier_pangolier_shield_crash_lua_motion:Jump()
	-- apply horizontal motion
	if self.distance>0 then
		if not self:ApplyHorizontalMotionController() then
			self.interrupted = true
			self:Destroy()
		end
	end

	-- apply vertical motion
	if self.height>0 then
		if not self:ApplyVerticalMotionController() then
			self.interrupted = true
			self:Destroy()
		end
	end
end

function modifier_pangolier_shield_crash_lua_motion:InitVerticalArc( height_start, height_max, height_end, duration )
	local height_end = height_end - height_start
	local height_max = height_max - height_start

	-- fail-safe1: height_max cannot be smaller than height delta
	if height_max<height_end then
		height_max = height_end+0.01
	end

	-- fail-safe2: height-max must be positive
	if height_max<=0 then
		height_max = 0.01
	end

	-- math magic
	local duration_end = ( 1 + math.sqrt( 1 - height_end/height_max ) )/2
	self.const1 = 4*height_max*duration_end/duration
	self.const2 = 4*height_max*duration_end*duration_end/(duration*duration)
end

function modifier_pangolier_shield_crash_lua_motion:GetVerticalPos( time )
	return self.const1*time - self.const2*time*time
end

function modifier_pangolier_shield_crash_lua_motion:GetVerticalSpeed( time )
	return self.const1 - 2*self.const2*time
end

--------------------------------------------------------------------------------
-- Helper
function modifier_pangolier_shield_crash_lua_motion:SetEndCallback( func )
	self.endCallback = func
end