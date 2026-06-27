faceless_void_time_walk_lua = class({})
LinkLuaModifier( "modifier_faceless_void_time_walk_lua", "heroes/faceless_void/faceless_void_time_walk_lua", LUA_MODIFIER_MOTION_HORIZONTAL )
LinkLuaModifier( "modifier_faceless_void_time_walk_lua_counter", "heroes/faceless_void/faceless_void_time_walk_lua" ,LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_faceless_void_time_walk_30lvl_sleep", "heroes/faceless_void/faceless_void_time_walk_lua" ,LUA_MODIFIER_MOTION_NONE )

function faceless_void_time_walk_lua:Spawn()
    if not IsServer() then
        return
    end
    Timers:CreateTimer(0.1,function()
        local abi = self:GetCaster():FindAbilityByName("faceless_void_time_walk_reverse_lua")
        if abi then
            abi:SetActivated(false)
        end
    end)
end

function faceless_void_time_walk_lua:GetBehavior()
    if self:GetCaster():HasScepter() or self:bIsUpgraded() then
        return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_ROOT_DISABLES + DOTA_ABILITY_BEHAVIOR_AOE
    end
    return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_ROOT_DISABLES
end

function faceless_void_time_walk_lua:GetAOERadius()
    if self:bIsUpgraded() then return self:GetSpecialValueFor("sleep_radius") end
    if self:GetCaster():HasScepter() then return self:GetSpecialValueFor("radius") end
    return 0
end

function faceless_void_time_walk_lua:GetCastRange()
    if IsClient() then
        return self:GetSpecialValueFor("range")
    end
    return 99999
end

function faceless_void_time_walk_lua:GetIntrinsicModifierName()
    if not self:GetCaster():IsIllusion() then
        return "modifier_faceless_void_time_walk_lua_counter"
    end
end

function faceless_void_time_walk_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "faceless_void_time_walk_30lvl"
	end
	return "faceless_void_time_walk"
end

function faceless_void_time_walk_lua:OnSpellStart()
	self.start_position = self:GetCaster():GetAbsOrigin()
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_faceless_void_time_walk_lua", 
	{
		duration = self:GetSpecialValueFor("range")/self:GetSpecialValueFor("speed")
	})
    
    local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_faceless_void/faceless_void_time_walk_slow.vpcf", PATTACH_POINT_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControl(pcf, 1, Vector(self:GetSpecialValueFor("radius"), 0, 0))
    EmitSoundOn("Hero_FacelessVoid.TimeWalk", self:GetCaster())

    ProjectileManager:ProjectileDodge(self:GetCaster())

    Timers:CreateTimer(1.5,function()
        local abi = self:GetCaster():FindAbilityByName("faceless_void_time_walk_reverse_lua")
        if abi then
            abi:SetActivated(false)
        end
    end)
end

faceless_void_time_walk_reverse_lua = class({})

function faceless_void_time_walk_reverse_lua:OnSpellStart()
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_faceless_void_time_walk_lua", 
	{
		duration = self:GetSpecialValueFor("range")/self:GetSpecialValueFor("speed"),
		point_x = self.reverse_position.x,
		point_y = self.reverse_position.y,
		point_z = self.reverse_position.z,
		reverse = 1
	})
    
    local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_faceless_void/faceless_void_time_walk_slow.vpcf", PATTACH_POINT_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControl(pcf, 1, Vector(self:GetSpecialValueFor("radius"), 0, 0))
    EmitSoundOn("Hero_FacelessVoid.TimeWalk", self:GetCaster())

    ProjectileManager:ProjectileDodge(self:GetCaster())
	self:SetActivated(false)
end

modifier_faceless_void_time_walk_lua = class({})

function modifier_faceless_void_time_walk_lua:OnCreated(data)
    if not IsServer() then
        return
    end
	self.start_pos = self:GetCaster():GetAbsOrigin()
	self.reverse = data.reverse == 1
    local point = self:GetAbility():GetCursorPosition()
	if data.point_x and data.point_y and data.point_z then
		point = Vector(data.point_x,data.point_y,data.point_z)
	end
    self.range = self:GetAbility():GetSpecialValueFor("range")
    local calc = point - self:GetCaster():GetAbsOrigin()
    self.direction = calc:Normalized()
    self.len = math.min(calc:Length2D(), self.range)
    local end_point = self:GetCaster():GetAbsOrigin() + self.direction * self.len
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_faceless_void/faceless_void_time_walk_preimage.vpcf", PATTACH_ABSORIGIN, self:GetParent())
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, end_point)
	if self.reverse then
    	ParticleManager:SetParticleControlEnt(particle, 2, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self:GetParent():GetForwardVector() * -1, true)
    else
    	ParticleManager:SetParticleControlEnt(particle, 2, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self:GetParent():GetForwardVector(), true)
	end
	ParticleManager:ReleaseParticleIndex(particle)

    local nfx = ParticleManager:CreateParticle("particles/units/heroes/hero_faceless_void/faceless_void_chrono_speed.vpcf", PATTACH_POINT_FOLLOW, self:GetCaster())
    self:AddParticle(nfx, false, false, -1, false, false)

    self:ApplyHorizontalMotionController()
end

function modifier_faceless_void_time_walk_lua:OnDestroy()
    if not IsServer() then
        return
    end
    self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_1_END)
	if not self.reverse then
        self:GetCaster():HealWithParams(self:GetCaster().time_walk_damage_taken, self:GetAbility(), false, false, self:GetParent(), false)

        if self:GetCaster():HasScepter() then
            local abi = self:GetCaster():FindAbilityByName("faceless_void_time_lock_lua")
            if abi and abi:GetLevel() > 0 then
                local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetAbility():GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
                for _,unit in pairs(units) do
                    abi:TimeLock(unit, true)
                end
            end
        end
        if self:GetCaster():HasShard() then
            local abi = self:GetCaster():FindAbilityByName("faceless_void_time_walk_reverse_lua")
            if abi then
                abi:SetActivated(true)
                abi.reverse_position = self.start_pos
            end
        end

        if self:GetAbility():bIsUpgraded() then
            local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_faceless_void/faceless_void_timedialate.vpcf", PATTACH_POINT_FOLLOW, self:GetCaster())
            ParticleManager:SetParticleControl(pcf, 1, Vector(600, 600, 600))
            EmitSoundOn("Hero_FacelessVoid.TimeDilation.Cast", self:GetCaster())

            local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetAbility():GetSpecialValueFor("sleep_radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
            for _,unit in pairs(units) do
                unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_faceless_void_time_walk_30lvl_sleep", {duration = 4 * (1 - unit:GetStatusResistance())})
            end
        end
    end
end

function modifier_faceless_void_time_walk_lua:UpdateHorizontalMotion( me, dt )
    local caster = self:GetParent()
    if self.len > 0 then
        local pos = GetGroundPosition(self:GetParent():GetAbsOrigin(), self:GetParent())
        self:GetParent():SetAbsOrigin(pos + self.direction * self:GetAbility():GetSpecialValueFor("speed")*dt)
        self.len = self.len - self:GetAbility():GetSpecialValueFor("speed")*dt
    else
        FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
        self:Destroy()
    end
end

function modifier_faceless_void_time_walk_lua:CheckState()
    return { 
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
        [MODIFIER_STATE_INVULNERABLE] = true
    }
end

function modifier_faceless_void_time_walk_lua:GetEffectName()
    return "particles/units/heroes/hero_faceless_void/faceless_void_time_walk.vpcf"
end

function modifier_faceless_void_time_walk_lua:GetStatusEffectName()
    return "particles/status_fx/status_effect_faceless_timewalk.vpcf"
end

function modifier_faceless_void_time_walk_lua:StatusEffectPriority()
    return 10
end

function modifier_faceless_void_time_walk_lua:IsHidden()
    return true
end

modifier_faceless_void_time_walk_lua_counter = class({}) 
function modifier_faceless_void_time_walk_lua_counter:IsPurgable()  return false end
function modifier_faceless_void_time_walk_lua_counter:IsDebuff()    return false end
function modifier_faceless_void_time_walk_lua_counter:IsHidden()    return true end

function modifier_faceless_void_time_walk_lua_counter:DeclareFunctions()
    return { 
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end

function modifier_faceless_void_time_walk_lua_counter:OnCreated()
    self.caster = self:GetCaster()
    self.damage_time = self:GetAbility():GetSpecialValueFor("backtrack_duration")
    self.caster.time_walk_damage_taken = 0
end

function modifier_faceless_void_time_walk_lua_counter:CustomOnTakeDamage( data )
    local unit = data.unit
    local damage_taken = data.damage
    if unit == self.caster then
        self.caster.time_walk_damage_taken = self.caster.time_walk_damage_taken + damage_taken
        Timers:CreateTimer(self.damage_time, function()
            if self.caster.time_walk_damage_taken then
                self.caster.time_walk_damage_taken = self.caster.time_walk_damage_taken - damage_taken
            end
        end)
    end
end

modifier_faceless_void_time_walk_30lvl_sleep = class({})
--Classifications template
function modifier_faceless_void_time_walk_30lvl_sleep:IsHidden()
    return false
end

function modifier_faceless_void_time_walk_30lvl_sleep:IsDebuff()
    return true
end

function modifier_faceless_void_time_walk_30lvl_sleep:IsPurgable()
    return true
end

function modifier_faceless_void_time_walk_30lvl_sleep:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_faceless_void_time_walk_30lvl_sleep:IsStunDebuff()
    return true
end

function modifier_faceless_void_time_walk_30lvl_sleep:RemoveOnDeath()
    return true
end

function modifier_faceless_void_time_walk_30lvl_sleep:DestroyOnExpire()
    return true
end

function modifier_faceless_void_time_walk_30lvl_sleep:CheckState()
    if IsServer() then
        return {
            [MODIFIER_STATE_STUNNED] = true,
            [MODIFIER_STATE_FROZEN] = true,
        }
    end
end

function modifier_faceless_void_time_walk_30lvl_sleep:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
        MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

function modifier_faceless_void_time_walk_30lvl_sleep:GetOverrideAnimation( params )
	return ACT_DOTA_DISABLED
end

function modifier_faceless_void_time_walk_30lvl_sleep:GetEffectName()
	return "particles/generic_gameplay/generic_sleep.vpcf"
end

function modifier_faceless_void_time_walk_30lvl_sleep:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

function modifier_faceless_void_time_walk_30lvl_sleep:CustomOnTakeDamage(data)
    if data.unit == self:GetParent() then
        if data.attacker == self:GetCaster() then
            if not self:GetCaster().proc_bush then
                self:Destroy()
            end
        else
            self:Destroy()
        end
    end
end