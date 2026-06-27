LinkLuaModifier("modifier_fire_remnant_shard", "heroes/ember_spirit/ember_spirit_fire_remnant_30lvl", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_fire_remnant_state", "heroes/ember_spirit/ember_spirit_fire_remnant_30lvl", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_fire_remnant_marker", "heroes/ember_spirit/ember_spirit_fire_remnant_30lvl", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_fire_remnant_motion_fly", "heroes/ember_spirit/ember_spirit_fire_remnant_30lvl", LUA_MODIFIER_MOTION_BOTH)

ember_spirit_fire_remnant_30lvl = class({})
ember_spirit_fire_remnant_30lvl.remenants = ember_spirit_fire_remnant_30lvl.remenants or {}

function ember_spirit_fire_remnant_30lvl:GetIntrinsicModifierName()
    return "modifier_fire_remnant_shard"
end

function ember_spirit_fire_remnant_30lvl:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "ember_spirit_fire_remnant_30lvl"
    end
    return "ember_spirit_fire_remnant"
end

function ember_spirit_fire_remnant_30lvl:OnUpgrade()
    local sub_ability = self:GetCaster():FindAbilityByName("ember_spirit_activate_fire_remnant_30lvl")
    if sub_ability then
        sub_ability:SetLevel(math.min(self:GetLevel(), 3))
    end
end

function ember_spirit_fire_remnant_30lvl:GetAssociatedSecondaryAbilities()
    return "ember_spirit_activate_fire_remnant_30lvl"
end

function ember_spirit_fire_remnant_30lvl:OnSpellStart()
    if not IsServer() then return end
    if self.remenants and #self.remenants >= 10 then
        self.remenants[1].modifier_fire_remnant_state:Destroy()
    end
    local point = self:GetCursorPosition()
    local direction = (point - self:GetCaster():GetAbsOrigin())
    direction.z = 0
    local distance = direction:Length2D()
    direction = direction:Normalized()
    local duration_remnant = self:GetSpecialValueFor("duration")
    local speed_multiplier = self:GetSpecialValueFor("speed_multiplier") / 100
    local caster_speed = self:GetCaster():GetMoveSpeedModifier(self:GetCaster():GetBaseMoveSpeed(), false) * speed_multiplier
    local modifier_fire_remnant_marker = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_fire_remnant_marker", {duration = duration_remnant})
    self:GetCaster():EmitSound("Hero_EmberSpirit.FireRemnant.Cast")
    local npc_dota_ember_spirit_remnant = CreateUnitByName("npc_dota_ember_spirit_remnant", point, true, nil, nil, self:GetCaster():GetTeamNumber())
    if npc_dota_ember_spirit_remnant then
        npc_dota_ember_spirit_remnant.active = false
        local modifier_fire_remnant_state = npc_dota_ember_spirit_remnant:AddNewModifier(self:GetCaster(), self, "modifier_fire_remnant_state", {duration = duration_remnant})
        if modifier_fire_remnant_state then
            modifier_fire_remnant_state.modifier_fire_remnant_marker = modifier_fire_remnant_marker
            npc_dota_ember_spirit_remnant.modifier_fire_remnant_state = modifier_fire_remnant_state
            local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_fire_remnant_trail.vpcf", PATTACH_CUSTOMORIGIN, nil)
            ParticleManager:SetParticleControlEnt(particle, 0, self:GetCaster(), PATTACH_CUSTOMORIGIN, nil, self:GetCaster():GetAbsOrigin(), true)
            ParticleManager:SetParticleControl(particle, 0, self:GetCaster():GetAbsOrigin())
            ParticleManager:SetParticleControl(particle, 1, direction * caster_speed)
            ParticleManager:SetParticleShouldCheckFoW(particle, false)
            npc_dota_ember_spirit_remnant.particle = particle
            table.insert(self.remenants, npc_dota_ember_spirit_remnant)
            local info = 
            {
                Ability = self,
                EffectName = "",
                vSpawnOrigin = self:GetCaster():GetAbsOrigin(),
                fDistance = distance,
                fStartRadius = 0,
                fEndRadius = 0,
                Source = caster,
                bHasFrontalCone = false,
                bReplaceExisting = false,
                iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_NONE,
                iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
                iUnitTargetType = DOTA_UNIT_TARGET_NONE,
                fExpireTime = GameRules:GetGameTime() + 30.0,
                bDeleteOnHit = true,
                vVelocity = direction * caster_speed,
                bProvidesVision = false,
                ExtraData = {npc_dota_ember_spirit_remnant = npc_dota_ember_spirit_remnant:entindex(), particle = particle}
            }
            local projectile = ProjectileManager:CreateLinearProjectile(info)
            npc_dota_ember_spirit_remnant.projectile_id = projectile
        end
    end
end

function ember_spirit_fire_remnant_30lvl:OnProjectileThink_ExtraData(vLocation, ExtraData)
    if ExtraData and ExtraData.npc_dota_ember_spirit_remnant then
        local npc_dota_ember_spirit_remnant = EntIndexToHScript(ExtraData.npc_dota_ember_spirit_remnant)
        if npc_dota_ember_spirit_remnant then
            npc_dota_ember_spirit_remnant:SetAbsOrigin(vLocation)
        end
    end
end

function ember_spirit_fire_remnant_30lvl:OnProjectileHit_ExtraData(hTarget, vLocation, ExtraData)
    if not IsServer() then return end
    local Seq = math.random(8,10)
    local radius = self:GetSpecialValueFor("radius")
    local npc_dota_ember_spirit_remnant = EntIndexToHScript(ExtraData.npc_dota_ember_spirit_remnant)
    if npc_dota_ember_spirit_remnant then
        npc_dota_ember_spirit_remnant.active = true
        local modifier_fire_remnant_state = npc_dota_ember_spirit_remnant.modifier_fire_remnant_state
        if modifier_fire_remnant_state then
            vLocation = GetGroundPosition(vLocation, npc_dota_ember_spirit_remnant)
            local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_fire_remnant.vpcf", PATTACH_CUSTOMORIGIN, npc_dota_ember_spirit_remnant)
            ParticleManager:SetParticleControl(particle, 0, vLocation)
            ParticleManager:SetParticleFoWProperties(particle, 0, -1, radius)
            ParticleManager:SetParticleControlEnt(particle, 1, self:GetCaster(), PATTACH_CUSTOMORIGIN_FOLLOW, nil, vLocation, true)
            ParticleManager:SetParticleControl(particle, 2, Vector(Seq, 0, 0))
            npc_dota_ember_spirit_remnant.particle = particle
            modifier_fire_remnant_state:AddParticle(particle, true, false, -1, false, false)
            if ExtraData.particle then
                ParticleManager:DestroyParticle(ExtraData.particle, true)
                ParticleManager:ReleaseParticleIndex(ExtraData.particle)
            end
            npc_dota_ember_spirit_remnant:EmitSound("Hero_EmberSpirit.FireRemnant.Create")
        end
    end
end

modifier_fire_remnant_marker = class({})
function modifier_fire_remnant_marker:IsHidden() return false end
function modifier_fire_remnant_marker:IsDebuff() return false end
function modifier_fire_remnant_marker:IsPurgable() return false end
function modifier_fire_remnant_marker:IsPurgeException() return false end
function modifier_fire_remnant_marker:IsStunDebuff() return false end
function modifier_fire_remnant_marker:RemoveOnDeath() return false end
function modifier_fire_remnant_marker:DestroyOnExpire() return false end
function modifier_fire_remnant_marker:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

modifier_fire_remnant_state = class({})
function modifier_fire_remnant_state:IsHidden() return true end
function modifier_fire_remnant_state:IsDebuff() return false end
function modifier_fire_remnant_state:IsPurgable() return false end
function modifier_fire_remnant_state:IsPurgeException() return false end
function modifier_fire_remnant_state:IsStunDebuff() return false end
function modifier_fire_remnant_state:RemoveOnDeath() return true end
function modifier_fire_remnant_state:DestroyOnExpire() return true end
function modifier_fire_remnant_state:CheckState()
	return 
    {
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_MAGIC_IMMUNE] = true,
		[MODIFIER_STATE_ROOTED] = true,
		[MODIFIER_STATE_UNSELECTABLE] = true,
		[MODIFIER_STATE_FORCED_FLYING_VISION] = true
    }
end
function modifier_fire_remnant_state:OnDestroy()
    if not IsServer() then return end
    if self.modifier_fire_remnant_marker then
        self.modifier_fire_remnant_marker:Destroy()
    end
    self:GetAbility().remenants = table.remove_item(self:GetAbility().remenants, self:GetParent())
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_hit.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleFoWProperties(particle, 0, -1, self:GetAbility():GetSpecialValueFor("radius"))
    ParticleManager:ReleaseParticleIndex(particle)
    UTIL_Remove(self:GetParent())
end

modifier_fire_remnant_shard = class({})
function modifier_fire_remnant_shard:IsHidden() return true end
function modifier_fire_remnant_shard:IsDebuff() return false end
function modifier_fire_remnant_shard:IsPurgable() return false end
function modifier_fire_remnant_shard:IsPurgeException() return false end
function modifier_fire_remnant_shard:IsStunDebuff() return false end
function modifier_fire_remnant_shard:RemoveOnDeath() return false end
function modifier_fire_remnant_shard:DestroyOnExpire() return false end
function modifier_fire_remnant_shard:CustomOnDeath(params)
    if not params.unit:IsRealHero() then return end
    local distance = (self:GetParent():GetAbsOrigin() - params.unit:GetAbsOrigin()):Length2D()
    if distance <= 400 and self:GetParent():HasModifier("modifier_item_aghanims_shard") then
        self:GetAbility():SetCurrentAbilityCharges(math.min(self:GetAbility():GetCurrentAbilityCharges() + 1, self:GetAbility():GetMaxAbilityCharges(self:GetAbility():GetLevel())))
    end
end

ember_spirit_activate_fire_remnant_30lvl = class({})

function ember_spirit_activate_fire_remnant_30lvl:OnUnStolen()
    self:GetParent():RemoveModifierByName("modifier_fire_remnant_motion_fly")
end

function ember_spirit_activate_fire_remnant_30lvl:GetAssociatedPrimaryAbilities()
    return "ember_spirit_fire_remnant_30lvl"
end

function ember_spirit_activate_fire_remnant_30lvl:OnAbilityPhaseStart()
    local ember_spirit_fire_remnant_30lvl = self:GetCaster():FindAbilityByName("ember_spirit_fire_remnant_30lvl")
    if ember_spirit_fire_remnant_30lvl and #ember_spirit_fire_remnant_30lvl.remenants > 0 then
        return true
    end
    local player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID())
    if player then
        CustomGameEventManager:Send_ServerToPlayer(player, "CreateIngameErrorMessage", {message = "#dota_hud_error_ember_spirit_no_active_remnants"})
    end
    return false
end

function ember_spirit_activate_fire_remnant_30lvl:OnSpellStart()
    if not IsServer() then return end
    local t = {}
    local ember_spirit_fire_remnant_30lvl = self:GetCaster():FindAbilityByName("ember_spirit_fire_remnant_30lvl")
    if not ember_spirit_fire_remnant_30lvl then return end
    local modifier_fire_remnant_motion_fly = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_fire_remnant_motion_fly", {})
    if modifier_fire_remnant_motion_fly then
        self:SetActivated(false)
    end
end

modifier_fire_remnant_motion_fly = class({})
function modifier_fire_remnant_motion_fly:IsHidden() return false end
function modifier_fire_remnant_motion_fly:IsDebuff() return false end
function modifier_fire_remnant_motion_fly:IsPurgable() return false end
function modifier_fire_remnant_motion_fly:IsPurgeException() return false end
function modifier_fire_remnant_motion_fly:IsStunDebuff() return false end
function modifier_fire_remnant_motion_fly:DestroyOnExpire() return false end

function modifier_fire_remnant_motion_fly:OnCreated()
    if not IsServer() then return end
    self.ember_spirit_fire_remnant_30lvl = self:GetCaster():FindAbilityByName("ember_spirit_fire_remnant_30lvl")
    if not self.ember_spirit_fire_remnant_30lvl then
        self:Destroy()
        return 
    end
    self.remenants = self.ember_spirit_fire_remnant_30lvl.remenants
    for _, remnant in pairs(self.remenants) do
        local modifier_fire_remnant_state = remnant:FindModifierByName("modifier_fire_remnant_state")
        if modifier_fire_remnant_state then
            modifier_fire_remnant_state:SetDuration(-1, true)
        end
    end
    self.last_relative_pos = self:GetParent():GetAbsOrigin()
    self.hitted_targets = {}
    self.target_position = self:GetAbility():GetCursorPosition()
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    self.speed = self:GetAbility():GetSpecialValueFor("speed")
    self.damage_tbl = 
    {
        attacker = self:GetCaster(),
        damage = self:GetAbility():GetSpecialValueFor("damage"),
        damage_type = DAMAGE_TYPE_MAGICAL,
        damage_flags = 0,
        ability = self:GetAbility()
    }
    self:GetCaster():EmitSound("Hero_EmberSpirit.FireRemnant.Activate")
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_remnant_dash.vpcf", PATTACH_CUSTOMORIGIN, self:GetParent())
	ParticleManager:SetParticleControlEnt(particle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(particle, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	self:AddParticle(particle, false, false, 15, false, false)
    if not self:ApplyHorizontalMotionController() then
        self:Destroy()
        return
    end
end

function modifier_fire_remnant_motion_fly:UpdateHorizontalMotion(me, dt)
    if not self.movement_speed or not self.direction then
        self:CalculateRemenant()
    end
    if not self.movement_speed or not self.direction then
        self:Destroy()
        return
    end
    if not self.current_remenant then
        self:Destroy()
        return
    end
    local current_position = self:GetParent():GetAbsOrigin()
    if self:GetParent():HasModifier("modifier_ember_spirit_sleight_of_fist_30lvl_caster") then
        current_position = self.last_relative_pos
    end
    self.remenant_position = self.current_remenant:GetAbsOrigin()
    self.direction = (self.current_remenant:GetAbsOrigin() - current_position)
    self.direction.z = 0
    self.direction = self.direction:Normalized()
    local new_pos = current_position + self.direction * self.movement_speed * dt
    local units = FindUnitsInLine(self:GetCaster():GetTeamNumber(), current_position, new_pos, nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE)
    for _,unit in pairs(units) do
        if not self.hitted_targets[unit] then
            self.damage_tbl.victim = unit
            ApplyDamage(self.damage_tbl)
            self.hitted_targets[unit] = true
        end
    end
    new_pos = GetGroundPosition(new_pos, self:GetParent())
    self:GetParent():SetOrigin(new_pos)
    GridNav:DestroyTreesAroundPoint(new_pos, 200, true)
    self.last_relative_pos = new_pos
    if (self.remenant_position - new_pos):Length2D() < 50 then
        if ProjectileManager:IsValidProjectile(self.current_remenant.projectile_id) then
            ProjectileManager:DestroyLinearProjectile(self.current_remenant.projectile_id)
        end
        GridNav:DestroyTreesAroundPoint(new_pos, self.radius, true)
        self.movement_speed = nil
        if self.current_remenant.particle then
            ParticleManager:DestroyParticle(self.current_remenant.particle, true)
            ParticleManager:ReleaseParticleIndex(self.current_remenant.particle)
        end
        self.hitted_targets = {}
        EmitSoundOnLocationWithCaster(new_pos, "Hero_EmberSpirit.FireRemnant.Explode", self:GetCaster())
        if self.current_remenant.modifier_fire_remnant_state then
            self.current_remenant.modifier_fire_remnant_state:Destroy()
        end
        if not self.current_remenant then
            self:Destroy()
        end
    end
end

function modifier_fire_remnant_motion_fly:FasterDestroy()
    if self.current_remenant and not self.current_remenant:IsNull() then
        if self.destoyed then return end
        self.destoyed = true
        self.last_point = self.current_remenant:GetAbsOrigin()
        if ProjectileManager:IsValidProjectile(self.current_remenant.projectile_id) then
            ProjectileManager:DestroyLinearProjectile(self.current_remenant.projectile_id)
        end
        self.movement_speed = nil
        if self.current_remenant.particle then
            ParticleManager:DestroyParticle(self.current_remenant.particle, true)
            ParticleManager:ReleaseParticleIndex(self.current_remenant.particle)
        end
        self.hitted_targets = {}
        if self.current_remenant.modifier_fire_remnant_state then
            self.current_remenant.modifier_fire_remnant_state:Destroy()
        end
    end
end

function modifier_fire_remnant_motion_fly:CalculateRemenant()
    if not self.remenants[1] then return end
    table.sort( self.remenants, function(a, b) 
        local len_cursor_a = (a:GetAbsOrigin() - self.target_position):Length2D()
        local len_cursor_b = (b:GetAbsOrigin() - self.target_position):Length2D()
        return len_cursor_a > len_cursor_b
    end)
    local d = self.remenants[1]:GetAbsOrigin() - self:GetParent():GetAbsOrigin()
    local direction = d:Normalized()
    local len = d:Length2D()
    if len > self.speed then
        self.movement_speed = len / 0.4
    else
        self.movement_speed = self.speed
    end
    self.direction = direction
    self.remenant_position = self.remenants[1]:GetAbsOrigin()
    self.current_remenant = self.remenants[1]
end

function modifier_fire_remnant_motion_fly:OnDestroy()
    if not IsServer() then return end
    if self.ember_spirit_fire_remnant_30lvl then
        --self.ember_spirit_fire_remnant_30lvl.remenants = {}
    end
    self:GetCaster():StopSound("Hero_EmberSpirit.FireRemnant.Activate")
    self:GetCaster():EmitSound("Hero_EmberSpirit.FireRemnant.Stop")
    local origin = self:GetParent():GetAbsOrigin()
    if self.last_point then
        origin = self.last_point
    end
    local parent = self:GetParent()
    Timers:CreateTimer(FrameTime(), function()
        FindClearSpaceForUnit(parent, origin, true)
    end)
    self:GetAbility():SetActivated(true)
end

function modifier_fire_remnant_motion_fly:OnHorizontalMotionInterrupted()
    self:FasterDestroy()
    self:Destroy()
end

function modifier_fire_remnant_motion_fly:OnVerticalMotionInterrupted()
    self:FasterDestroy()
    self:Destroy()
end

function modifier_fire_remnant_motion_fly:CheckState()
	return 
    {
        --[MODIFIER_STATE_STUNNED] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_MAGIC_IMMUNE] = true,
		[MODIFIER_STATE_UNSELECTABLE] = true
	}
end

function modifier_fire_remnant_motion_fly:DeclareFunctions()
	return 
    {
		MODIFIER_PROPERTY_IGNORE_CAST_ANGLE
	}
end

function modifier_fire_remnant_motion_fly:GetModifierIgnoreCastAngle()
	return 1
end