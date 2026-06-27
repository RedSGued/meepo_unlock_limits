LinkLuaModifier("modifier_custom_void_remnant_thinker", "heroes/void_spirit/void_spirit_aether_remnant_custom", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_custom_void_remnant_target", "heroes/void_spirit/void_spirit_aether_remnant_custom", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_custom_void_remnant_handler", "heroes/void_spirit/void_spirit_aether_remnant_custom", LUA_MODIFIER_MOTION_NONE)

void_spirit_aether_remnant_custom = class({})

function void_spirit_aether_remnant_custom:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "void_spirit_aether_remnant_30lvl"
    end
    return "void_spirit_aether_remnant"
end

function void_spirit_aether_remnant_custom:Precache(context)
    PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/void_spirit_attack_alt_blur.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/void_spirit_attack_alt_02_blur.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/aether_remnant/void_spirit_aether_remnant_run.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/aether_remnant/void_spirit_aether_remnant_pre.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/aether_remnant/void_spirit_aether_remnant_watch.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/aether_remnant/void_spirit_aether_remnant_pull.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_void_spirit/aether_remnant/void_spirit_aether_remnant_flash.vpcf", context )
    PrecacheResource( "particle", "particles/status_fx/status_effect_void_spirit_aether_remnant.vpcf", context )
end

function void_spirit_aether_remnant_custom:GetBehavior()
    if self:GetCaster():HasModifier("modifier_custom_void_remnant_handler") then
        return DOTA_ABILITY_BEHAVIOR_NO_TARGET
    end
    return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_DONT_RESUME_MOVEMENT + DOTA_ABILITY_BEHAVIOR_VECTOR_TARGETING
end

function void_spirit_aether_remnant_custom:GetCastRange(vLocation, hTarget)
    if self:bIsUpgraded() then
        return self.BaseClass.GetCastRange(self, vLocation, hTarget) + 1500
    end
    return self.BaseClass.GetCastRange(self, vLocation, hTarget)
end

function void_spirit_aether_remnant_custom:OnSpellStart()
    if not IsServer() then return end
    self:Teleport()
end

function void_spirit_aether_remnant_custom:Teleport()
    local modifier_custom_void_remnant_handler = self:GetCaster():FindModifierByName("modifier_custom_void_remnant_handler")
    if modifier_custom_void_remnant_handler then
        local thinker = modifier_custom_void_remnant_handler.thinker
        if thinker and not thinker:IsNull() then
            local original_modifier = thinker:FindModifierByName("modifier_custom_void_remnant_thinker")
            if original_modifier then
                
                local start_pos = self:GetCaster():GetAbsOrigin()
                local end_pos = original_modifier.check_origin
                local enemies = FindUnitsInLine(self:GetCaster():GetTeamNumber(), start_pos, end_pos, nil, 170, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, DOTA_UNIT_TARGET_FLAG_CAN_BE_SEEN)
                for _, enemy in pairs(enemies) do
                    particle = ParticleManager:CreateParticle("particles/units/heroes/hero_void_spirit/astral_step/void_spirit_astral_step_dmg.vpcf", PATTACH_POINT_FOLLOW, enemy)
                    ParticleManager:SetParticleControlEnt(particle, 0, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(), false)
                    self:GetCaster():PerformAttack(enemy, false, false, true, false, false, false, false)
                    ApplyDamage({
                        attacker = self:GetCaster(),
                        victim = enemy,
                        damage = self:GetSpecialValueFor("impact_damage"),
                        damage_type = self:GetAbilityDamageType(),
                        ability = self
                    })
                end

                local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_void_spirit/astral_step/void_spirit_astral_step.vpcf", PATTACH_WORLDORIGIN, self:GetCaster() )
                ParticleManager:SetParticleControl( effect_cast, 0, self:GetCaster():GetAbsOrigin() )
                ParticleManager:SetParticleControl( effect_cast, 1, original_modifier.check_origin )
                ParticleManager:ReleaseParticleIndex( effect_cast )
                FindClearSpaceForUnit(self:GetCaster(), original_modifier.check_origin, true)
            end
        end
        modifier_custom_void_remnant_handler:Destroy()
    end
end

function void_spirit_aether_remnant_custom:OnVectorCastStart(vStartLocation, vDirection)
    local modifier_custom_void_remnant_handler = self:GetCaster():FindModifierByName("modifier_custom_void_remnant_handler")
    if modifier_custom_void_remnant_handler then
        self:Teleport()
        return
    end
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    if point == self:GetCaster():GetAbsOrigin() then 
        point = self:GetCaster():GetAbsOrigin() + 10*self:GetCaster():GetForwardVector()
    end 
    local thinker = CreateModifierThinker( caster,  self, "modifier_custom_void_remnant_thinker",  { dir_x = vDirection.x, dir_y = vDirection.y, dir_z = vDirection.z},  point, caster:GetTeamNumber(), false)
    caster:EmitSound("Hero_VoidSpirit.AetherRemnant.Cast")
    if self:bIsUpgraded() then
        self:EndCooldown()
        local modifier_custom_void_remnant_handler = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_custom_void_remnant_handler", {duration = 3})
        modifier_custom_void_remnant_handler.thinker = thinker
    end
end

local STATE_RUN = 1
local STATE_DELAY = 2
local STATE_WATCH = 3
local STATE_PULL = 4

modifier_custom_void_remnant_thinker = class({})

function modifier_custom_void_remnant_thinker:OnCreated( kv )
    self.interval = FrameTime()
    self.delay = self:GetAbility():GetSpecialValueFor( "activation_delay" )
    self.speed = self:GetAbility():GetSpecialValueFor( "projectile_speed" )
    self.width = self:GetAbility():GetSpecialValueFor( "remnant_watch_radius" )
    self.distance = self:GetAbility():GetSpecialValueFor( "remnant_watch_distance" )
    self.watch_vision = self:GetAbility():GetSpecialValueFor( "watch_path_vision_radius" )
    self.duration = self:GetAbility():GetSpecialValueFor( "duration" )
    self.pull_duration = self:GetAbility():GetSpecialValueFor( "pull_duration" )
    self.pull = self:GetAbility():GetSpecialValueFor( "pull_destination" )
    self.damage = self:GetAbility():GetSpecialValueFor( "impact_damage" )
    self.damage_tick_rate = self:GetAbility():GetSpecialValueFor("damage_tick_rate")
    self.creep_damage_pct = self:GetAbility():GetSpecialValueFor("creep_damage_pct")/100
    self.truesight_range = self:GetAbility():GetSpecialValueFor("truesight_range")
    self.rotation_speed = self:GetAbility():GetSpecialValueFor("rotation_speed")
    self.angle = 0

    self.creeps_count = 1
    if not IsServer() then return end
    self.abilityDamageType = self:GetAbility():GetAbilityDamageType()
    self.abilityTargetTeam = self:GetAbility():GetAbilityTargetTeam()
    self.abilityTargetType = self:GetAbility():GetAbilityTargetType()
    self.abilityTargetFlags = self:GetAbility():GetAbilityTargetFlags()
    self.origin = self:GetParent():GetAbsOrigin()
    self.start_origin = self:GetCaster():GetAbsOrigin()
    if kv.new_point_x then
        self.start_origin = Vector(kv.new_point_x, kv.new_point_y, kv.new_point_z)
        self.duration = kv.new_duration
    end
    self.direction = Vector( kv.dir_x, kv.dir_y, kv.dir_z )
    self.target = GetGroundPosition( self.origin + self.direction * self.distance, nil )
    local run_dist = (self.origin-self.start_origin):Length2D()
    local run_delay = run_dist/self.speed
    local delay_teleportation = run_dist/self.speed
    self.check_origin = self.start_origin
    local check_direction = self.origin - self.check_origin
    self.check_direction = check_direction:Normalized()
    Timers:CreateTimer(FrameTime(), function()
        delay_teleportation = delay_teleportation - FrameTime()
        self.check_origin = self.check_origin + self.check_direction * (self.speed * FrameTime())
        if delay_teleportation <= 0 then
            return
        end
        return FrameTime()
    end)
    self.state = STATE_RUN
    self:StartIntervalThink( run_delay )
    self:PlayEffects1()
end

function modifier_custom_void_remnant_thinker:OnRefresh( kv )
	if not IsServer() then return end
	self.state = kv.state
end

function modifier_custom_void_remnant_thinker:OnDestroy()
	if not IsServer() then return end
	self:GetParent():StopSound( "Hero_VoidSpirit.AetherRemnant.Spawn_lp" )
	self:PlayEffects5()
	UTIL_Remove( self:GetParent() )
end

function modifier_custom_void_remnant_thinker:OnIntervalThink()
	if self.state == STATE_RUN then
		self.state = STATE_DELAY
		self:StartIntervalThink( self.delay )
		self:PlayEffects2()
		return
	elseif self.state == STATE_DELAY then
		self.state = STATE_WATCH
		self:StartIntervalThink( self.interval )
		self:SetDuration( self.duration, false )
        local talent = self:GetCaster():FindAbilityByName("special_bonus_unique_void_spirit_7")
        local radius
        if talent then
            radius = talent:GetLevel() >= 1 and talent:GetSpecialValueFor("value")
            self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_custom_true_sight", {aura_radius = radius})
        end
		self:PlayEffects3()
		return
	elseif self.state == STATE_WATCH then
		self:WatchLogic()
	else
		self:StartIntervalThink( -1 )
	end
end

function modifier_custom_void_remnant_thinker:WatchLogic()
    if not IsServer() then return end
    AddFOWViewer( self:GetParent():GetTeamNumber(), self.origin, self.watch_vision, 0.1, true)
    AddFOWViewer( self:GetParent():GetTeamNumber(), self.origin + self.direction*self.distance/2, self.watch_vision, 0.1, true)
    AddFOWViewer( self:GetParent():GetTeamNumber(), self.target, self.watch_vision, 0.1, true)
    if self.truesight_range > 0 and not self.true_sight_modifier then
        self.true_sight_modifier = CreateModifierThinker(self:GetCaster(), self, "modifier_custom_true_sight", {aura_radius = self.truesight_range, duration = self:GetRemainingTime()}, self.origin, self:GetCaster():GetTeamNumber(), false)
    end
    if self.truesight_range > 0 and not self.true_sight_modifier_second then
        self.true_sight_modifier_second = CreateModifierThinker(self:GetCaster(), self, "modifier_custom_true_sight", {aura_radius = self.truesight_range, duration = self:GetRemainingTime()}, self.origin + self.direction*self.distance/2, self:GetCaster():GetTeamNumber(), false)
    end

    local origin = self.origin + 150*self.direction
    local targets_flag = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
    if self:GetCaster():HasShard() then
        targets_flag = DOTA_UNIT_TARGET_HERO
    end

    self.second_target = RotatePosition(origin, QAngle(0, self.angle, 0), self.target)
    local enemies_heroes = FindUnitsInLine( self:GetCaster():GetTeamNumber(), origin, self.target, nil,	 self.width, self.abilityTargetTeam, targets_flag, self.abilityTargetFlags)
    if self.rotation_speed > 0 then
        local second_enemies = FindUnitsInLine( self:GetCaster():GetTeamNumber(), origin, self.second_target, nil, self.width, self.abilityTargetTeam, targets_flag, self.abilityTargetFlags)
        for _, second_enemy in pairs(second_enemies) do
            if not table.contains(enemies_heroes, second_enemy) then
                table.insert( enemies_heroes,second_enemy )
            end
        end
        self:PlayEffects3Second()
    end
    if self:GetCaster():HasShard() then
        self.creeps_count = self.creeps_count + self.interval
        if self.creeps_count >= 1 then 
            self.creeps_count = 0
            local enemies_creeps = FindUnitsInLine( self:GetCaster():GetTeamNumber(), origin, self.target, nil, self.width, self.abilityTargetTeam, DOTA_UNIT_TARGET_BASIC, self.abilityTargetFlags)
            if self.rotation_speed > 0 then
                local second_creeps = FindUnitsInLine( self:GetCaster():GetTeamNumber(), origin, self.second_target, nil, self.width, self.abilityTargetTeam, DOTA_UNIT_TARGET_BASIC, self.abilityTargetFlags)
                for _, second_enemy in pairs(second_creeps) do
                    if not table.contains(enemies_creeps, second_enemy) then
                        table.insert( enemies_creeps, second_enemy )
                    end
                end
            end
            for _,creep in pairs(enemies_creeps) do 
                local damageTable = {victim = creep, attacker = self:GetCaster(), damage = self.damage * self.creep_damage_pct, damage_type = self.abilityDamageType, ability = self:GetAbility(), }
                ApplyDamage(damageTable)
            end
        end
    end
    self.angle = self.angle + self.rotation_speed * 30 * self.interval * -1
    if #enemies_heroes==0 then return end
    local min = 999
    local min_i = 0
    for i,enemy in pairs(enemies_heroes) do 
        if enemy:HasModifier("modifier_custom_void_remnant_target") then 
            table.remove(enemies_heroes,i)
        end
    end
    if #enemies_heroes==0 then return end
    for i = 1,#enemies_heroes do
        if (enemies_heroes[i]:GetAbsOrigin() - origin):Length2D() <= min then 
            min = (enemies_heroes[i]:GetAbsOrigin() - origin):Length2D()
            min_i = i
        end
    end
    if min_i == 0 then return end
    local enemy = enemies_heroes[min_i]
    local stun_duration = self.pull_duration*(1 - enemy:GetStatusResistance())
    enemy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_custom_void_remnant_target", {duration = stun_duration, pos_x = self.origin.x, pos_y = self.origin.y, pull = self.pull, durat = self.pull_duration })
    ApplyDamage({victim = enemy, attacker = self:GetCaster(), damage = self.damage, damage_type = self.abilityDamageType, ability = self:GetAbility()})
    self.state = STATE_PULL
    self:SetDuration( self.pull_duration*(1 - enemy:GetStatusResistance()), false )
    local direction = enemy:GetOrigin()-self.origin
    local dist = direction:Length2D()
    direction.z = 0
    direction = direction:Normalized()
    AddFOWViewer( self:GetParent():GetTeamNumber(), self.origin, self.watch_vision, self.pull_duration, true)
    AddFOWViewer( self:GetParent():GetTeamNumber(), self.origin + direction*dist/2, self.watch_vision, self.pull_duration, true)
    AddFOWViewer( self:GetParent():GetTeamNumber(), enemy:GetOrigin(), self.watch_vision, self.pull_duration, true)
    self:PlayEffects4( enemy )
    if self.second_watch_pcf then
        ParticleManager:DestroyParticle(self.second_watch_pcf, false)
        ParticleManager:ReleaseParticleIndex(self.second_watch_pcf)
    end
end

function modifier_custom_void_remnant_thinker:PlayEffects1()
    local direction = self.origin-self.start_origin
    direction.z = 0
    direction = direction:Normalized()
    local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_void_spirit/aether_remnant/void_spirit_aether_remnant_run.vpcf", PATTACH_CUSTOMORIGIN, self:GetParent() )
    ParticleManager:SetParticleControlEnt(effect_cast, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetOrigin() , true)
    ParticleManager:SetParticleControl( effect_cast, 1, direction * self.speed )
    ParticleManager:SetParticleControlForward( effect_cast, 0, -direction )
    self.effect_cast = effect_cast
    self:GetParent():EmitSound("Hero_VoidSpirit.AetherRemnant")
end

function modifier_custom_void_remnant_thinker:PlayEffects2()
    if self.effect_cast then
        ParticleManager:DestroyParticle( self.effect_cast, false )
        ParticleManager:ReleaseParticleIndex( self.effect_cast )
    end
    local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_void_spirit/aether_remnant/void_spirit_aether_remnant_pre.vpcf", PATTACH_CUSTOMORIGIN, self:GetParent() )
    ParticleManager:SetParticleControl( effect_cast, 0, self.origin )
    ParticleManager:SetParticleControlForward( effect_cast, 0, self.direction )
    ParticleManager:SetParticleControlEnt( effect_cast, 1, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
    self.effect_cast = effect_cast
end

function modifier_custom_void_remnant_thinker:PlayEffects3()
    if self.effect_cast then
        ParticleManager:DestroyParticle( self.effect_cast, false )
        ParticleManager:ReleaseParticleIndex( self.effect_cast )
    end
    local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_void_spirit/aether_remnant/void_spirit_aether_remnant_watch.vpcf", PATTACH_CUSTOMORIGIN, self:GetParent() )
    ParticleManager:SetParticleControl( effect_cast, 0, self.origin )
    ParticleManager:SetParticleControl( effect_cast, 1, self.target )
    ParticleManager:SetParticleControlEnt(effect_cast, 3, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
    ParticleManager:SetParticleControlForward( effect_cast, 0, self.direction )
    ParticleManager:SetParticleControlForward( effect_cast, 2, self.direction )
    self.effect_cast = effect_cast
    self:GetParent():EmitSound("Hero_VoidSpirit.AetherRemnant.Spawn_lp")
end

function modifier_custom_void_remnant_thinker:PlayEffects3Second()
    if not self.second_watch_pcf then
        self.second_watch_pcf = ParticleManager:CreateParticle( "particles/units/heroes/hero_void_spirit/aether_remnant/void_spirit_aether_remnant_watch.vpcf", PATTACH_CUSTOMORIGIN, self:GetParent() )
        ParticleManager:SetParticleControl( self.second_watch_pcf, 0, self.origin )
        ParticleManager:SetParticleControlEnt(self.second_watch_pcf, 3, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
    end
    ParticleManager:SetParticleControl( self.second_watch_pcf, 1, self.second_target )
    local second_forward = RotatePosition(Vector(0, 0, 0), QAngle(0, self.angle, 0), self.direction)
    ParticleManager:SetParticleControlTransformForward( self.second_watch_pcf, 0, self.origin, second_forward)
    ParticleManager:SetParticleControlTransformForward( self.second_watch_pcf, 2, self.origin, second_forward)
end

function modifier_custom_void_remnant_thinker:PlayEffects4( target, illusion )
    if self.effect_cast then
        ParticleManager:DestroyParticle( self.effect_cast, false )
        ParticleManager:ReleaseParticleIndex( self.effect_cast )
    end
    local direction = target:GetOrigin()-self.origin
    direction.z = 0
    direction = -direction:Normalized()
    local effect_cast = ParticleManager:CreateParticle("particles/units/heroes/hero_void_spirit/aether_remnant/void_spirit_aether_remnant_pull.vpcf", PATTACH_CUSTOMORIGIN, self:GetParent() )
    ParticleManager:SetParticleControlEnt(effect_cast, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
    ParticleManager:SetParticleControlEnt(effect_cast, 1, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetAbsOrigin(), true )
    ParticleManager:SetParticleControl(effect_cast, 2, Vector(target:GetAbsOrigin().x, target:GetAbsOrigin().y, target:GetAbsOrigin().z + 150) )
    ParticleManager:SetParticleControlForward( effect_cast, 2, direction )
    ParticleManager:SetParticleControl(effect_cast, 3, self.origin )
    self.effect_cast = effect_cast
    self:GetParent():EmitSound("Hero_VoidSpirit.AetherRemnant.Triggered")
    target:EmitSound("Hero_VoidSpirit.AetherRemnant.Target")
end

function modifier_custom_void_remnant_thinker:PlayEffects5()
    if self.effect_cast then
        ParticleManager:DestroyParticle( self.effect_cast, false )
        ParticleManager:ReleaseParticleIndex( self.effect_cast )
    end
    local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_void_spirit/aether_remnant/void_spirit_aether_remnant_flash.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
    ParticleManager:SetParticleControl( effect_cast, 3, self:GetParent():GetOrigin() )
    ParticleManager:ReleaseParticleIndex( effect_cast )
    self:GetParent():EmitSound("Hero_VoidSpirit.AetherRemnant.Destroy")
end

function modifier_custom_void_remnant_thinker:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_PROVIDES_FOW_POSITION
    }
end

function modifier_custom_void_remnant_thinker:GetModifierProvidesFOWVision() 
    return 1 
end

modifier_custom_void_remnant_target = class({})
function modifier_custom_void_remnant_target:IsHidden() return false end
function modifier_custom_void_remnant_target:IsDebuff() return true end
function modifier_custom_void_remnant_target:IsStunDebuff() return true end
function modifier_custom_void_remnant_target:IsPurgable() return true end

function modifier_custom_void_remnant_target:OnCreated( kv )
    if not IsServer() then return end
    self.target = Vector( kv.pos_x, kv.pos_y, 0 )
    local dist = (self:GetParent():GetOrigin()-self.target):Length2D()
    self.speed = kv.pull/100*dist/kv.durat
    if not self:GetParent():IsDebuffImmune() then 
        self:GetParent():MoveToPosition( self.target )
    end
    self.mod = self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_truesight", {})
end

function modifier_custom_void_remnant_target:OnRefresh( kv )
    self:OnCreated( kv )
end

function modifier_custom_void_remnant_target:OnDestroy()
    if not IsServer() then return end
    if not self:GetParent():IsDebuffImmune() then 
        self:GetParent():Stop()
    end 
    if self.mod and not self.mod:IsNull() then
        self.mod:Destroy()
    end
end

function modifier_custom_void_remnant_target:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE,
    }
end

function modifier_custom_void_remnant_target:GetModifierMoveSpeed_Absolute()
    if IsServer() then 
        return self.speed 
    end
end

function modifier_custom_void_remnant_target:CheckState()
    return
    {
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
        [MODIFIER_STATE_TAUNTED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_DISARMED] = true
    }
end

function modifier_custom_void_remnant_target:GetStatusEffectName()
	return "particles/status_fx/status_effect_void_spirit_aether_remnant.vpcf"
end

function modifier_custom_void_remnant_target:StatusEffectPriority()
	return MODIFIER_PRIORITY_NORMAL
end

modifier_custom_void_remnant_handler = class({})
function modifier_custom_void_remnant_handler:IsPurgeException() return false end
function modifier_custom_void_remnant_handler:RemoveOnDeath() return false end
function modifier_custom_void_remnant_handler:IsPurgable() return false end
function modifier_custom_void_remnant_handler:OnDestroy()
    if not IsServer() then return end
    self:GetAbility():UseResources(false, false, false, true)
end