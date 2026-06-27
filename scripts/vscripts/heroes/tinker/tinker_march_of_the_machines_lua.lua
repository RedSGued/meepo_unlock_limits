LinkLuaModifier( "modifier_tinker_laser_30lvl", "heroes/tinker/tinker_march_of_the_machines_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_tinker_laser_blind_30lvl", "heroes/tinker/tinker_march_of_the_machines_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_tinker_defense_matrix_30lvl", "heroes/tinker/tinker_march_of_the_machines_lua.lua", LUA_MODIFIER_MOTION_NONE )

tinker_march_of_the_machines_lua = class({})

function tinker_march_of_the_machines_lua:OnCreated()
    self.tinker_rearm_30lvl = false
    self.tinker_laser_30lvl = false
    self.tinker_defense_matrix_30lvl = false
end

function tinker_march_of_the_machines_lua:OnAbilityUpgrade(hUpgradeAbility)
    if not self.tinker_rearm_30lvl and hUpgradeAbility:GetAbilityName() == "tinker_rearm" and hUpgradeAbility:bIsUpgraded() then
        self.tinker_rearm_30lvl = true
        local abi = self:GetCaster():AddAbility("tinker_rearm_30lvl")
        abi:SetLevel(hUpgradeAbility:GetLevel())
        abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
        self:GetCaster():SwapAbilities("tinker_rearm", "tinker_rearm_30lvl", false, true)
    end
    if not self.tinker_laser_30lvl and hUpgradeAbility:GetAbilityName() == "tinker_laser" and hUpgradeAbility:bIsUpgraded() then
        self.tinker_laser_30lvl = true
        local abi = self:GetCaster():AddAbility("tinker_laser_30lvl")
        abi:SetLevel(hUpgradeAbility:GetLevel())
        abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
        self:GetCaster():SwapAbilities("tinker_laser", "tinker_laser_30lvl", false, true)
        self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_tinker_laser_30lvl", {})
    end
    if not self.tinker_defense_matrix_30lvl and hUpgradeAbility:GetAbilityName() == "tinker_defense_matrix" and hUpgradeAbility:bIsUpgraded() then
        self.tinker_defense_matrix_30lvl = true
        local abi = self:GetCaster():AddAbility("tinker_defense_matrix_30lvl")
        abi:SetLevel(hUpgradeAbility:GetLevel())
        abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
        self:GetCaster():SwapAbilities("tinker_defense_matrix", "tinker_defense_matrix_30lvl", false, true)
        self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_tinker_defense_matrix_30lvl", {})
    end
    if hUpgradeAbility:GetAbilityName() == "tinker_deploy_turrets" then
        if hUpgradeAbility:bIsUpgraded() and not self.tinker_defense_matrix_30lvl then
            self.tinker_defense_matrix_30lvl = true
            local old_abi = self:GetCaster():FindAbilityByName("tinker_defense_matrix")
            if old_abi then
                old_abi:SetHidden(false)
            end
            local abi = self:GetCaster():AddAbility("tinker_defense_matrix_30lvl")
            abi:SetLevel(hUpgradeAbility:GetLevel())
            self:GetCaster():SwapAbilities("tinker_defense_matrix", "tinker_defense_matrix_30lvl", false, true)
            self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_tinker_defense_matrix_30lvl", {})
        end
    end
    if hUpgradeAbility:GetAbilityName() == "tinker_defense_matrix_30lvl" then
        local abi = self:GetCaster():FindAbilityByName("tinker_heat_seeking_missile")
        if abi then
            abi:SetLevel(hUpgradeAbility:GetLevel())
        end
    end
end

function tinker_march_of_the_machines_lua:OnAbilityPhaseStart()
    EmitSoundOn("Hero_Tinker.March_of_the_Machines.Cast", self:GetCaster())
    return true
end

function tinker_march_of_the_machines_lua:OnAbilityPhaseInterrupted()
    StopSoundOn("Hero_Tinker.March_of_the_Machines.Cast", self:GetCaster())
end

function tinker_march_of_the_machines_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "tinker_march_of_the_machines_30lvl"
    end
    return "tinker_march_of_the_machines"
end

function tinker_march_of_the_machines_lua:OnSpellStart()
    local caster = self:GetCaster()
    
    local point = self:GetCursorPosition()
    local caster_pos_start = caster:GetAbsOrigin()
    local startPos = caster:GetAbsOrigin()
    local dir = (point - startPos):Normalized()
    startPos = startPos + dir * self:GetSpecialValueFor("radius") * -1
    local spawn_line = RotatePosition(Vector(0,0,0), QAngle(0,90,0), dir)

    local collision_radius = self:GetSpecialValueFor("collision_radius")
    local speed = self:GetSpecialValueFor("speed")
    local distance = self:GetSpecialValueFor("distance")
    local machines_per_sec = self:GetSpecialValueFor("machines_per_sec")
    local duration = self:GetSpecialValueFor("duration")
    local heal_per_second = self:GetSpecialValueFor("heal_per_second")
    local target_team = DOTA_UNIT_TARGET_TEAM_ENEMY
    if heal_per_second > 0 then
        target_team = DOTA_UNIT_TARGET_TEAM_BOTH
    end
    local max_robots = machines_per_sec * duration
    local spawn_rate = 1 / machines_per_sec
    local current_robots = 0

    local is_upgraded = self:bIsUpgraded()
    EmitSoundOnLocationWithCaster(startPos, "Hero_Tinker.March_of_the_Machines", caster)
    Timers:CreateTimer(function()
        local randoVect = RandomInt(-900,900)
        pointRando = startPos + spawn_line * randoVect
        if current_robots < max_robots then

            local info = {
                EffectName = "particles/units/heroes/hero_tinker/tinker_machine.vpcf",
                Ability = self,
                Source = caster,
                vSpawnOrigin = pointRando, 
                fStartRadius = collision_radius,
                fEndRadius = collision_radius,
                vVelocity = dir*speed,
                fDistance = distance,
                iUnitTargetTeam = target_team,
                iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
                iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
                bDeleteOnHit = false,
                fExpireTime = GameRules:GetGameTime() + 10.0,
            }
            ProjectileManager:CreateLinearProjectile( info )
            if is_upgraded and (caster_pos_start - self:GetCaster():GetAbsOrigin()):Length2D() < 500 then
                return spawn_rate
            end
            current_robots = current_robots + 1
            return spawn_rate
        else
            return nil
        end
    end)
end

function tinker_march_of_the_machines_lua:OnProjectileHit(hTarget, vLocation)
    local caster = self:GetCaster()

    if hTarget ~= nil then
        if hTarget:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
            hTarget:AddNewModifier(self:GetCaster(), self, "modifier_tinker_repair_bots", {duration = self:GetSpecialValueFor("heal_duration")})
            return false
        end
        local damage = self:GetSpecialValueFor("damage")
        local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), vLocation, nil, self:GetSpecialValueFor("splash_radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
        for _,enemy in pairs(units) do
            ApplyDamage({
                victim = enemy,
                attacker = caster,
                damage = damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                damage_flags = DOTA_DAMAGE_FLAG_NONE,
                ability = self
            })
        end
        return true
    end
end

modifier_tinker_laser_30lvl = class({})
--Classifications template
function modifier_tinker_laser_30lvl:IsHidden()
    return true
end

function modifier_tinker_laser_30lvl:IsDebuff()
    return false
end

function modifier_tinker_laser_30lvl:IsPurgable()
    return false
end

function modifier_tinker_laser_30lvl:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_tinker_laser_30lvl:IsStunDebuff()
    return false
end

function modifier_tinker_laser_30lvl:RemoveOnDeath()
    return false
end

function modifier_tinker_laser_30lvl:DestroyOnExpire()
    return false
end

function modifier_tinker_laser_30lvl:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end

function modifier_tinker_laser_30lvl:CustomOnTakeDamage(data)
    if data.inflictor == self:GetAbility() then
        data.unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_tinker_laser_blind_30lvl", {duration = self:GetAbility():GetSpecialValueFor("blind_duration")})
    end
end

modifier_tinker_laser_blind_30lvl = class({})
--Classifications template
function modifier_tinker_laser_blind_30lvl:IsHidden()
    return false
end

function modifier_tinker_laser_blind_30lvl:IsDebuff()
    return true
end

function modifier_tinker_laser_blind_30lvl:IsPurgable()
    return true
end

function modifier_tinker_laser_blind_30lvl:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_tinker_laser_blind_30lvl:IsStunDebuff()
    return false
end

function modifier_tinker_laser_blind_30lvl:RemoveOnDeath()
    return true
end

function modifier_tinker_laser_blind_30lvl:DestroyOnExpire()
    return true
end

function modifier_tinker_laser_blind_30lvl:CheckState()
    return {
        [MODIFIER_STATE_BLIND] = true,
    }
end

modifier_tinker_defense_matrix_30lvl = class({})
--Classifications template
function modifier_tinker_defense_matrix_30lvl:IsHidden()
    return true
end

function modifier_tinker_defense_matrix_30lvl:IsDebuff()
    return false
end

function modifier_tinker_defense_matrix_30lvl:IsPurgable()
    return false
end

function modifier_tinker_defense_matrix_30lvl:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_tinker_defense_matrix_30lvl:IsStunDebuff()
    return false
end

function modifier_tinker_defense_matrix_30lvl:RemoveOnDeath()
    return false
end

function modifier_tinker_defense_matrix_30lvl:DestroyOnExpire()
    return false
end

function modifier_tinker_defense_matrix_30lvl:OnCreated()
    if not IsServer() then
        return
    end
    self.abi = self:GetCaster():AddAbility("tinker_heat_seeking_missile")
    self.abi:SetLevel(ABILITIES_LIST_LEVELS_INFO.tinker_defense_matrix)
end

function modifier_tinker_defense_matrix_30lvl:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
    }
end

function modifier_tinker_defense_matrix_30lvl:CustomOnAbilityFullyCast(data)
    if data.ability == self:GetAbility() then
        self.abi:OnSpellStart()
    end
end