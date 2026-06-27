LinkLuaModifier("modifier_ability_map_edge_boss_hit", "abilities/units/map_edge_boss/ability_map_edge_boss_hit", LUA_MODIFIER_MOTION_NONE)

ability_map_edge_boss_hit = class({})

function ability_map_edge_boss_hit:Precache(context)
	PrecacheResource("particle", "particles/units/heroes/hero_primal_beast/primal_beast_pulverize_hit.vpcf", context)
	PrecacheResource("particle", "particles/treant_protector_boss/throne_snakes/throne_snakes.vpcf", context)
end

function ability_map_edge_boss_hit:GetCastRange(vLocation, hTarget)
    if IsClient() then
        return 500
    end
end

function ability_map_edge_boss_hit:OnAbilityPhaseStart()
    self:GetCaster():EmitSound("boss_head_hit_cast")
    return true
end

function ability_map_edge_boss_hit:OnAbilityPhaseInterrupted()
    self:GetCaster():StopSound("boss_head_hit_cast")
end

function ability_map_edge_boss_hit:OnSpellStart()
    if not IsServer() then return end

    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_ability_map_edge_boss_hit", {duration = 5})
    local main_damage = self:GetSpecialValueFor("main_damage")
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, 500, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
    for _, unit in ipairs(units) do
        ApplyDamage({attacker = self:GetCaster(), victim = unit, damage_type = DAMAGE_TYPE_PURE, ability = self, damage = main_damage + unit:GetMaxHealth() * 0.05})
    end
    
    
    local particle_point = self:GetCaster():GetAbsOrigin() - self:GetCaster():GetForwardVector() * 400

    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_primal_beast/primal_beast_pulverize_hit.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, particle_point)
    ParticleManager:ReleaseParticleIndex(particle)


    local angle = 15
    Timers:CreateTimer(0.5, function()
        self:StartPrimal()
    end)
end

function ability_map_edge_boss_hit:Anim()
    self:GetCaster():StartGestureFadeWithSequenceSettings(ACT_DOTA_CAST_ABILITY_6)
    Timers:CreateTimer(0.75, function()
        --self:GetCaster():EmitSound("Hero_Brewmaster.ThunderClap")
        local particle_point = self:GetCaster():GetAbsOrigin() - self:GetCaster():GetForwardVector() * 400
        local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_primal_beast/primal_beast_pulverize_hit.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(particle, 0, particle_point)
        ParticleManager:ReleaseParticleIndex(particle)
    end)
end

modifier_ability_map_edge_boss_hit = class({})
function modifier_ability_map_edge_boss_hit:IsHidden() return true end
function modifier_ability_map_edge_boss_hit:IsPurgable() return false end
function modifier_ability_map_edge_boss_hit:IsPurgeException() return false end
function modifier_ability_map_edge_boss_hit:RemoveOnDeath() return false end
function modifier_ability_map_edge_boss_hit:CheckState()
    return
    {
        [MODIFIER_STATE_STUNNED] = true,
    }
end

function ability_map_edge_boss_hit:StartPrimal()
    local waves = 3
    local projectiles = 6
    local angle = 360 / projectiles
    local direction = RotatePosition(Vector(0,0,0), QAngle(0,RandomInt(0, 60), 0), self:GetCaster():GetLeftVector())
    local interval = 3 / waves
    
    Timers:CreateTimer( function()
        self:Anim()
        for i = 1, projectiles do
            local localDir = RotateVector2D( direction, ToRadians(angle)*(i-1) )
            self:FireUproarProjectile( localDir )
            self:GetCaster():EmitSound("boss_hit_slit")
        end
        waves = waves - 1
        if waves > 0 then
            return interval
        end
    end)
end

function RotateVector2D(vector, theta)
    local xp = vector.x*math.cos(theta)-vector.y*math.sin(theta)
    local yp = vector.x*math.sin(theta)+vector.y*math.cos(theta)
    return Vector(xp,yp,vector.z):Normalized()
end

function ToRadians(degrees)
	return degrees * math.pi / 180
end

function ToDegrees(radians)
	return radians * 180 / math.pi 
end

function ability_map_edge_boss_hit:FireUproarProjectile( direction, position, position_2, position_3 )
	local caster = self:GetCaster() 
	
	local projectileSpeed = 600
	local projectileWidth = 75
	local projectileDistance = 600
		
	self.projectiles = self.projectiles or {}
	local projectile = self:FireLinearProjectile("", direction * projectileSpeed, projectileDistance, projectileWidth, {origin = position} )
	self.projectiles[projectile] = {secondProjectile = position ~= nil, direction = direction, ThirdProjectile = position_2 ~= nil, FourProjectile = position_3 ~= nil,}

	self:FireParticle("particles/treant_protector_boss/throne_snakes/throne_snakes.vpcf", PATTACH_WORLDORIGIN, nil, {[0] = position or caster:GetAbsOrigin(), [1] = direction * projectileSpeed, [3] = Vector( 0, projectileDistance/ projectileSpeed, 0 )} )
end

function ability_map_edge_boss_hit:FireParticle(effect, attach, owner, cps)
	local FX = ParticleManager:CreateParticle(effect, attach, owner)
	if cps then
		for cp, value in pairs(cps) do
			if type(value) == "userdata" then
				ParticleManager:SetParticleControl(FX, tonumber(cp), value)
			else
				ParticleManager:SetParticleControlEnt(FX, cp, owner, attach, value, owner:GetAbsOrigin(), true)
			end
		end
	end
	ParticleManager:ReleaseParticleIndex(FX)
end

function ability_map_edge_boss_hit:FireLinearProjectile(FX, velocity, distance, width, data)
	local internalData = data or {}
	local info = {
		EffectName = FX,
		Ability = self,
		vSpawnOrigin = internalData.origin or self:GetCaster():GetAbsOrigin(), 
		fStartRadius = width,
		fEndRadius = internalData.width_end or width,
		vVelocity = velocity,
		fDistance = distance,
		Source = internalData.source or self:GetCaster(),
		iUnitTargetTeam = internalData.team or DOTA_UNIT_TARGET_TEAM_ENEMY,
		iUnitTargetType = internalData.type or DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		iUnitTargetFlags = internalData.flags or DOTA_UNIT_TARGET_FLAG_NONE,
		ExtraData = internalData.extraData
	}
	return ProjectileManager:CreateLinearProjectile( info )
end

function ability_map_edge_boss_hit:OnProjectileHitHandle( target, position, projectile )
	local caster = self:GetCaster()
	if target then
		ApplyDamage({ victim = target, attacker = self:GetCaster(), damage = self:GetSpecialValueFor("second_damage") + target:GetHealth() * 0.05, damage_type = DAMAGE_TYPE_PURE})
	elseif not self.projectiles[projectile].secondProjectile then -- end of first projectile
		local waves = 2
		local angle = 30
		for i = 1, waves do
			local localDir = RotateVector2D( self.projectiles[projectile].direction, ToRadians( angle ) * (-1)^i * math.ceil( i / 2 ) )
			self:FireUproarProjectile( localDir, position )
            EmitSoundOnLocationWithCaster(position, "boss_hit_slit", self:GetCaster())
		end
		--self.projectiles[projectile] = nil
	elseif not self.projectiles[projectile].ThirdProjectile then -- end of third projectile
        local waves = 2
        local angle = 30
        for i = 1, waves do
            local localDir = RotateVector2D( self.projectiles[projectile].direction, ToRadians( angle ) * (-1)^i * math.ceil( i / 2 ) )
            self:FireUproarProjectile( localDir, position, position )
            EmitSoundOnLocationWithCaster(position, "boss_hit_slit", self:GetCaster())
        end
        --self.projectiles[projectile] = nil
    elseif not self.projectiles[projectile].FourProjectile then -- end of third projectile
        local waves = 2
        local angle = 30
        for i = 1, waves do
            local localDir = RotateVector2D( self.projectiles[projectile].direction, ToRadians( angle ) * (-1)^i * math.ceil( i / 2 ) )
            self:FireUproarProjectile( localDir, position, position, position )
            EmitSoundOnLocationWithCaster(position, "boss_hit_slit", self:GetCaster())
        end
        self.projectiles[projectile] = nil
    end
end