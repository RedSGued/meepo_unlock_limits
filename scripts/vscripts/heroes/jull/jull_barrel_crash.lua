LinkLuaModifier("modifier_jull_barrel_crash", "heroes/jull/jull_barrel_crash", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_jull_barrel_crash_thinker", "heroes/jull/jull_barrel_crash", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_jull_barrel_crash_slow", "heroes/jull/jull_barrel_crash", LUA_MODIFIER_MOTION_NONE)

jull_barrel_crash = class({})

function jull_barrel_crash:Precache(context)
    PrecacheResource( "particle", 'particles/jull_mark.vpcf', context )
    PrecacheResource( "particle", 'particles/jull/jull_barrels.vpcf', context )
end

function jull_barrel_crash:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function jull_barrel_crash:OnSpellStart()
    if not IsServer() then return end
    self.point = self:GetCursorPosition()
    local dir = self.point - self:GetCaster():GetAbsOrigin()
    dir.z = 0
    local length = dir:Length2D()
    dir = dir:Normalized()
    if length <= self:GetSpecialValueFor("min_range") then
        self.point = self:GetCaster():GetAbsOrigin() + dir * self:GetSpecialValueFor("min_range")
    end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_jull_barrel_crash", {})
end

function jull_barrel_crash:OnProjectileHit_ExtraData(target, vLocation, data)
    EmitSoundOnLocationWithCaster(vLocation, "Underlord_Jull.Barrels_Explode", self:GetCaster())
    local thinker = EntIndexToHScript(data.thinker)
    if thinker and not thinker:IsNull() then
        UTIL_Remove(thinker)
    end
    if target and target ~= self:GetCaster() then
        local enemies = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), vLocation, nil, 150, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
        for _,enemy in pairs(enemies) do
            if enemy:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
                enemy:Heal(self:GetSpecialValueFor("heal"), self)
            else
                ApplyDamage({victim = enemy, attacker = self:GetCaster(), damage = self:GetSpecialValueFor("damage"), damage_type = DAMAGE_TYPE_MAGICAL, ability = self})
                enemy:AddNewModifier(self:GetCaster(), self, "modifier_jull_barrel_crash_slow", {duration = self:GetSpecialValueFor("slow_duration") * (1 - enemy:GetStatusResistance())})
            end
        end
        return true
    elseif target == nil then
        local enemies = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), vLocation, nil, 150, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
        for _,enemy in pairs(enemies) do
            if enemy:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
                enemy:Heal(self:GetSpecialValueFor("heal"), self)
            else
                ApplyDamage({victim = enemy, attacker = self:GetCaster(), damage = self:GetSpecialValueFor("damage"), damage_type = DAMAGE_TYPE_MAGICAL, ability = self})
                enemy:AddNewModifier(self:GetCaster(), self, "modifier_jull_barrel_crash_slow", {duration = self:GetSpecialValueFor("slow_duration") * (1 - enemy:GetStatusResistance())})
            end
        end
    end
end

function jull_barrel_crash:OnProjectileThink_ExtraData(vLocation, data)
    if data.thinker then
        local thinker = EntIndexToHScript(data.thinker)
        if thinker and not thinker:IsNull() then
            thinker:SetAbsOrigin(vLocation)
        end
    end
end

modifier_jull_barrel_crash = class({})
function modifier_jull_barrel_crash:IsHidden() return true end
function modifier_jull_barrel_crash:IsPurgable() return false end
function modifier_jull_barrel_crash:IsPurgeException() return false end
function modifier_jull_barrel_crash:OnCreated()
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("particles/jull_mark.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, self:GetAbility().point)
    self:AddParticle(particle, false, false, -1, false, false)
    self:GetCaster():SetBodygroupByName("barell", 1)
    self.timer = self:GetAbility():GetChannelTime() / self:GetAbility():GetSpecialValueFor("count")
    self.delay_cast = self:GetAbility():GetChannelTime() / self:GetAbility():GetSpecialValueFor("count")
    self.delay = self:GetAbility():GetSpecialValueFor("delay")
    self.barrel = 0
    self:StartIntervalThink(FrameTime())
end

function modifier_jull_barrel_crash:OnDestroy()
    if not IsServer() then return end
    self:GetCaster():SetBodygroupByName("barell", 0)
end

function modifier_jull_barrel_crash:OnIntervalThink()
    if not IsServer() then return end
    if not self:GetCaster():IsChanneling() then
        self:Destroy()
        return
    end
    self.timer = self.timer + FrameTime()
    if self.timer >= self.delay_cast then
        self.timer = 0
        self:SpawnBarrel()
    end
end

function modifier_jull_barrel_crash:SpawnBarrel()
    if not IsServer() then return end
    local point_new = self:GetAbility().point

    local points = 
    {
        [0] = RotatePosition(self:GetCaster():GetAbsOrigin(), QAngle(0,90,0), self:GetCaster():GetAbsOrigin() - self:GetCaster():GetForwardVector() * 400),
        [1] = RotatePosition(self:GetCaster():GetAbsOrigin(), QAngle(0,-90,0), self:GetCaster():GetAbsOrigin() - self:GetCaster():GetForwardVector() * 400),
    }
    local barrel_spawn_point = points[self.barrel]
    if self.barrel == 1 then
        self.barrel = 0
    else
        self.barrel = 1
    end
    local projectile_direction = (Vector( point_new.x-barrel_spawn_point.x, point_new.y-barrel_spawn_point.y, 0 )):Normalized()
    local projectile_distance = (barrel_spawn_point - point_new):Length2D()
    local thinker = CreateModifierThinker(self:GetCaster(), self:GetAbility(), "modifier_jull_barrel_crash_thinker", {}, barrel_spawn_point, self:GetCaster():GetTeamNumber(), false)
	local info = 
    {
		Source = self:GetCaster(),
		Ability = self:GetAbility(),
		vSpawnOrigin = barrel_spawn_point,
	    bDeleteOnHit = true,
	    iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_BOTH,
	    iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
	    iUnitTargetType = DOTA_UNIT_TARGET_HERO,
	    EffectName = "particles/jull/jull_barrels.vpcf",
	    fDistance = projectile_distance,
	    fStartRadius = 100,
	    fEndRadius = 100,
		vVelocity = projectile_direction * 600,
		bHasFrontalCone = false,
		bReplaceExisting = false,
		fExpireTime = GameRules:GetGameTime() + 10.0,
		bProvidesVision = true,
		iVisionRadius = 100,
		iVisionTeamNumber = self:GetCaster():GetTeamNumber(),
		ExtraData = 
        {
            thinker = thinker:entindex(),
		}
	}
	ProjectileManager:CreateLinearProjectile(info)
end

modifier_jull_barrel_crash_thinker = class({})
function modifier_jull_barrel_crash_thinker:IsHidden() return true end
function modifier_jull_barrel_crash_thinker:IsPurgable() return false end
function modifier_jull_barrel_crash_thinker:OnCreated()
    EmitSoundOn("Underlord_Jull.Barrels_Cast", self:GetParent())
end
function modifier_jull_barrel_crash_thinker:OnDestroy()
    StopSoundOn("Underlord_Jull.Barrels_Cast", self:GetParent())
end

modifier_jull_barrel_crash_slow = class({})
--Classifications template
function modifier_jull_barrel_crash_slow:IsHidden()
    return false
end

function modifier_jull_barrel_crash_slow:IsDebuff()
    return true
end

function modifier_jull_barrel_crash_slow:IsPurgable()
    return true
end

function modifier_jull_barrel_crash_slow:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_jull_barrel_crash_slow:IsStunDebuff()
    return false
end

function modifier_jull_barrel_crash_slow:RemoveOnDeath()
    return true
end

function modifier_jull_barrel_crash_slow:DestroyOnExpire()
    return true
end

function modifier_jull_barrel_crash_slow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_jull_barrel_crash_slow:GetModifierMoveSpeedBonus_Percentage()
    return self:GetAbility():GetSpecialValueFor("slow") * -1
end