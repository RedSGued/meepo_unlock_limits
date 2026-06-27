LinkLuaModifier("modifier_pudge_meat_hook_custom", "heroes/pudge/pudge_meat_hook_custom", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_pudge_meat_hook_custom_thinker", "heroes/pudge/pudge_meat_hook_custom", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_pudge_meat_hook_custom_debuff", "heroes/pudge/pudge_meat_hook_custom", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_pudge_meat_hook_custom_motion", "heroes/pudge/pudge_meat_hook_custom", LUA_MODIFIER_MOTION_BOTH)

pudge_meat_hook_custom = class({})

function pudge_meat_hook_custom:Precache( context )
    PrecacheResource("particle", "particles/pudge_meathook_2.vpcf", context )
    PrecacheResource("particle", "particles/pw/ref_pudge_meathook_chain.vpcf", context )
    PrecacheResource("particle", "particles/units/heroes/hero_bloodseeker/bloodseeker_rupture.vpcf", context )
    PrecacheModel("models/heroes/pudge/righthook.vmdl", context)
end

function pudge_meat_hook_custom:GetAssociatedPrimaryAbilities()
    if self:GetLevel() < 30 then
        return "pudge_meat_hook"
    end
end

function pudge_meat_hook_custom:IsHiddenWhenStolen()
    return true
end

function pudge_meat_hook_custom:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "pudge_meat_hook"
    end
    return "pudge_meat_hook"
end

function pudge_meat_hook_custom:OnUpgrade()
    if self:GetLevel() == self:GetUpgradeLevel() then
        self:ToggleAltCast()
    end
end

function pudge_meat_hook_custom:GetBehavior()
    if self:bIsUpgraded() then
        return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_IGNORE_BACKSWING + 1099511627776
    end
    return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_IGNORE_BACKSWING
end

function pudge_meat_hook_custom:OnAbilityPhaseStart()
    self:GetCaster():StartGesture( ACT_DOTA_OVERRIDE_ABILITY_1 )
    return true
end

function pudge_meat_hook_custom:OnAbilityPhaseInterrupted()
    self:GetCaster():RemoveGesture( ACT_DOTA_OVERRIDE_ABILITY_1 )
end

function pudge_meat_hook_custom:OnOwnerDied()
    self:GetCaster():RemoveGesture( ACT_DOTA_OVERRIDE_ABILITY_1 )
    self:GetCaster():RemoveGesture( ACT_DOTA_CHANNEL_ABILITY_1 )
end

function pudge_meat_hook_custom:OnSpellStart()
    if not IsServer() then return end
    local point = self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector() * 5
    if self:GetLevel() < self:GetUpgradeLevel() or not self:GetAltCastState() then
        local pudge_meat_hook = self:GetCaster():FindAbilityByName("pudge_meat_hook")
        if pudge_meat_hook then
            pudge_meat_hook:OnSpellStart()
        end
        if self:GetCaster():HasShard() then
            pudge_meat_hook:UseResources(false, false, false, true)
            Timers:CreateTimer(FrameTime(),function()
                if pudge_meat_hook:IsCooldownReady() then
                    pudge_meat_hook:EndCooldown()
                    return
                end
                if pudge_meat_hook:GetCooldownTimeRemaining() < self:GetCooldownTimeRemaining() then
                    self:EndCooldown()
                    self:StartCooldown(pudge_meat_hook:GetCooldownTimeRemaining())
                    return
                end
                return FrameTime()
            end)
        end
        return
    end
    self:EndCooldown()
    local duration = self:GetSpecialValueFor("duration") + (0.4 * (self:GetCaster():GetCountItemsInInventoryAndBackpack(nil, "item_aether_lens_lua") + self:GetCaster():GetCountItemsInInventoryAndBackpack(nil, "item_ethereal_blade_lua")))
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_pudge_meat_hook_custom", {duration = duration, x = point.x, y = point.y})
end

function pudge_meat_hook_custom:SetUpTarget( target, fake )
    local hook_speed_mod = self:GetSpecialValueFor("hook_speed")
    local hook_particle = ParticleManager:CreateParticle( "particles/pudge_meathook_2.vpcf", PATTACH_CUSTOMORIGIN, nil )
    ParticleManager:SetParticleAlwaysSimulate( hook_particle )
    ParticleManager:SetParticleControlEnt( hook_particle, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_weapon_chain_rt", self:GetCaster():GetOrigin(), true )
    ParticleManager:SetParticleControlEnt( hook_particle, 1, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetOrigin(), true )
    ParticleManager:SetParticleControl( hook_particle, 2, Vector(hook_speed_mod, hook_speed_mod, hook_speed_mod) )
    if fake then
        ParticleManager:SetParticleControl( hook_particle, 4, Vector( 1, 0, 0 ) )
        ParticleManager:SetParticleControl( hook_particle, 5, Vector( 0, 0, 0 ) )
    else
        ParticleManager:SetParticleControl( hook_particle, 4, Vector(0, 0, 0 ) )
        ParticleManager:SetParticleControl( hook_particle, 5, Vector(1, 0, 0 ) )
    end
    ParticleManager:SetParticleControlEnt( hook_particle, 7, self:GetCaster(), PATTACH_CUSTOMORIGIN, nil, self:GetCaster():GetOrigin(), true )
    local info = 
    {
        Ability = self,
        iMoveSpeed = hook_speed_mod,
        Source = target,
        bDodgeable = false,
        Target = self:GetCaster(),
        iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION
    }
    local distance = (target:GetAbsOrigin() - self:GetCaster():GetAbsOrigin())
    distance.z = 0
    local duration = distance:Length2D() / hook_speed_mod
    local direction = distance:Normalized()
    local projectile_id = ProjectileManager:CreateTrackingProjectile( info )
    local mod = target:AddNewModifier(self:GetCaster(), self, "modifier_pudge_meat_hook_custom_debuff", {particle = hook_particle, duration = duration, projectile_id = tonumber(projectile_id), damage = distance:Length2D() / 100 * self:GetSpecialValueFor("distance_to_damage")})
    mod.projectile_id = projectile_id
    Timers:CreateTimer(duration, function()
        if hook_particle then
            ParticleManager:DestroyParticle(hook_particle, true)
        end
    end)
    if not fake then
        EmitSoundOnLocationWithCaster(target:GetAbsOrigin(), "Hero_Pudge.AttackHookImpact", self:GetCaster())
    end
    if self:GetCaster():HasModifier("modifier_item_aghanims_shard") and target:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
        self:EndCooldown()
        self:StartCooldown(self:GetCooldown(self:GetLevel()) / 2)
    end
    local modifier_pudge_meat_hook_custom = self:GetCaster():FindModifierByName("modifier_pudge_meat_hook_custom")
    if modifier_pudge_meat_hook_custom then
        modifier_pudge_meat_hook_custom:Destroy()
    end
end

modifier_pudge_meat_hook_custom = class({})
function modifier_pudge_meat_hook_custom:IsHidden() return true end
function modifier_pudge_meat_hook_custom:IsPurgable() return false end
function modifier_pudge_meat_hook_custom:IsPurgeException() return false end
function modifier_pudge_meat_hook_custom:RemoveOnDeath() return true end
function modifier_pudge_meat_hook_custom:OnCreated(params)
	if not IsServer() then return end
    self.start_point = Vector(params.x, params.y, 0)
    self:GetAbility():SetActivated(false)
    self:GetParent():EmitSound("Hero_Pudge.AttackHookExtend")
    self:StartIntervalThink(0.05)
    MeepoBossMode:AddedOrdersModifier(self)
end

function modifier_pudge_meat_hook_custom:OnIntervalThink()
    if not IsServer() then return end
    self:StartIntervalThink(-1)
    local origin_spawn = self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector() * 50
    local hook_model = "models/heroes/pudge/righthook.vmdl"
    local hHook = self:GetCaster():GetTogglableWearable( DOTA_LOADOUT_TYPE_WEAPON )
    if hHook then
        hook_model = hHook:GetModelName()
        hHook:AddEffects( EF_NODRAW )
    end
    self.direction = self:GetCaster():GetForwardVector()
	local hook_unit = CreateUnitByName( "npc_dota_pudge_target_hook", origin_spawn, true, nil, nil, self:GetCaster():GetTeamNumber() )
    hook_unit:SetAbsOrigin(origin_spawn + Vector(0, 0, 96))
    hook_unit:SetForwardVector(self.direction)
    hook_unit:SetModel(hook_model)
    hook_unit:SetOriginalModel(hook_model)
    hook_unit:SetModelScale(1.2)
    hook_unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_pudge_meat_hook_custom_thinker", {})
    self.modifier_pudge_meat_hook_custom_motion = hook_unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_pudge_meat_hook_custom_motion", {direction_x = self.direction.x, direction_y = self.direction.y})
	PlayerResource:SetCameraTarget(self:GetCaster():GetPlayerOwnerID(), hook_unit) 
    self.hook_unit = hook_unit
end

function modifier_pudge_meat_hook_custom:OnDestroy()
	if not IsServer() then return end
    local caster = self:GetCaster()
    self:GetAbility():UseResources(false, false, false, true)
    self:GetAbility():SetActivated(true)
    local hHook = self:GetCaster():GetTogglableWearable( DOTA_LOADOUT_TYPE_WEAPON )
    if hHook ~= nil then
        hHook:RemoveEffects( EF_NODRAW )
    end
    self:GetCaster():StopSound("Hero_Pudge.AttackHookExtend")
    PlayerResource:SetCameraTarget(self:GetCaster():GetPlayerOwnerID(), self:GetCaster())
    Timers:CreateTimer(0.01, function()
        PlayerResource:SetCameraTarget(caster:GetPlayerOwnerID(), nil)
    end)
    self:GetCaster():RemoveGesture(ACT_DOTA_OVERRIDE_ABILITY_1);
    self:GetParent():StartGesture(ACT_DOTA_CHANNEL_ABILITY_1)
    if self.modifier_pudge_meat_hook_custom_motion then
        self.modifier_pudge_meat_hook_custom_motion:Destroy()
    end
    UTIL_Remove(self.hook_unit)
end

function modifier_pudge_meat_hook_custom:CheckState()
	return
	{
		[MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_MUTED] = true,
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_DISARMED] = true,
	}
end

function modifier_pudge_meat_hook_custom:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_DISABLE_TURNING,
        MODIFIER_PROPERTY_PROVIDES_FOW_POSITION
    }
end

function modifier_pudge_meat_hook_custom:GetModifierDisableTurning()
    return 1
end

function modifier_pudge_meat_hook_custom:GetModifierProvidesFOWVision()
    return 1
end

function modifier_pudge_meat_hook_custom:OnOrder( params )
    if params.unit ~= self:GetParent() then return end
    local position = params.new_pos
    if params.order_type == DOTA_UNIT_ORDER_STOP or params.order_type == DOTA_UNIT_ORDER_HOLD_POSITION or params.order_type == DOTA_UNIT_ORDER_CONTINUE then
        self:Destroy()
        self:GetParent():Stop()
        return
    end
    if params.order_type==DOTA_UNIT_ORDER_MOVE_TO_POSITION or
        params.order_type==DOTA_UNIT_ORDER_MOVE_TO_DIRECTION
    then
        if self.modifier_pudge_meat_hook_custom_motion then
            self.modifier_pudge_meat_hook_custom_motion:SetDirection( position )
        end
    elseif 
        params.order_type==DOTA_UNIT_ORDER_MOVE_TO_TARGET or
        params.order_type==DOTA_UNIT_ORDER_ATTACK_TARGET
    then
        if params.target and IsValidCustom(params.target) then
            if self.modifier_pudge_meat_hook_custom_motion then
                self.modifier_pudge_meat_hook_custom_motion:SetDirection( params.target:GetOrigin() )
            end
        end
    end
end

modifier_pudge_meat_hook_custom_motion = class({})
function modifier_pudge_meat_hook_custom_motion:IsHidden() return true end
function modifier_pudge_meat_hook_custom_motion:IsPurgable() return false end
function modifier_pudge_meat_hook_custom_motion:IsPurgeException() return false end
function modifier_pudge_meat_hook_custom_motion:RemoveOnDeath() return false end
function modifier_pudge_meat_hook_custom_motion:OnCreated(params)
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.hook_particles = {}
    self.turn_rate = 180
    self.target_dir = Vector(params.direction_x, params.direction_y, 0)
    self.current_dir = self.target_dir
    self.turn_speed = FrameTime() * self.turn_rate
    self.forward_hook = self.target_dir
    self.target = nil
    local hook_particle = ParticleManager:CreateParticle("particles/pw/ref_pudge_meathook_chain.vpcf", PATTACH_CUSTOMORIGIN, nil)
    ParticleManager:SetParticleControlEnt( hook_particle, 0, self.parent, PATTACH_POINT_FOLLOW, "attach_chain", self.parent:GetOrigin(), true)
    ParticleManager:SetParticleControlEnt( hook_particle, 1, self.caster, PATTACH_POINT_FOLLOW, "attach_weapon_chain_rt", self.caster:GetOrigin(), true)
    self:AddParticle(hook_particle, false, false, -1, false, false)
    table.insert(self.hook_particles, hook_particle)
    self:ApplyHorizontalMotionController()
    self:ApplyVerticalMotionController()
end

function modifier_pudge_meat_hook_custom_motion:SetDirection( vec )
    if vec.x == self.parent:GetAbsOrigin().x and vec.y == self.parent:GetAbsOrigin().y then 
        vec = self.parent:GetAbsOrigin() + 100 * self.parent:GetForwardVector()
    end
    self.target_dir = ((vec-self.parent:GetOrigin())*Vector(1,1,0)):Normalized()
    self.face_target = false
end

function modifier_pudge_meat_hook_custom_motion:TurnLogic()
    if self.face_target then return end
    local current_angle = VectorToAngles(self.current_dir).y
    local target_angle = VectorToAngles(self.target_dir).y
    local angle_diff = AngleDiff(current_angle, target_angle)
    local sign = -1
    if angle_diff < 0 then 
        sign = 1 
    end
    if math.abs(angle_diff) < 1.1 * self.turn_speed then
        self.current_dir = self.target_dir
        self.face_target = true
    else
        self.current_dir = RotatePosition(Vector(0,0,0), QAngle(0, sign * self.turn_speed, 0), self.current_dir)
    end
    local ang = VectorToAngles(self.current_dir)
    self.parent:SetAbsAngles(ang.x, ang.y, ang.z)
end

function modifier_pudge_meat_hook_custom_motion:UpdateHorizontalMotion( me, dt )
    self:UpdatePfx()
    self:TurnLogic()
    local new_origin = self.parent:GetAbsOrigin() + self.parent:GetForwardVector() * self:GetAbility():GetSpecialValueFor("hook_speed") * dt
    self.parent:SetAbsOrigin(new_origin)
    AddFOWViewer(self.parent:GetTeamNumber(), self.parent:GetAbsOrigin(), self:GetAbility():GetSpecialValueFor("vision_radius"), dt, true)
	local units = FindUnitsInRadius(self.parent:GetTeamNumber(), self.parent:GetOrigin(), nil, 100, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE, FIND_CLOSEST, false )
	for _, unit in pairs(units) do
        if not self.target then
            if unit and not unit:IsAncient() and unit ~= self.caster then
                self.target = unit
                self:GetAbility():SetUpTarget( unit )
                break
            end
        end
    end
end

function modifier_pudge_meat_hook_custom_motion:UpdateVerticalMotion( me, dt )
    local origin = self.parent:GetAbsOrigin()
    local height = 96
    local new_pos = GetGroundPosition(origin, self.parent) + Vector( 0, 0, height )
    self.parent:SetOrigin( new_pos )
end

function modifier_pudge_meat_hook_custom_motion:UpdatePfx()
    if self.forward_hook == nil or self.forward_hook ~= self.parent:GetForwardVector() then
        local chain_rt = self.parent:GetAttachmentOrigin(self.parent:ScriptLookupAttachment("attach_chain"))
        self.forward_hook = self.parent:GetForwardVector()
        local last_particle = self.hook_particles[#self.hook_particles]

        if #self.hook_particles == 1 then
            ParticleManager:SetParticleControlEnt(last_particle, 1, self.caster, PATTACH_POINT_FOLLOW, "attach_weapon_chain_rt", self.caster:GetOrigin(), true )
            ParticleManager:SetParticleControlEnt(last_particle, 0, self.parent, PATTACH_ABSORIGIN, "attach_chain", self.parent:GetOrigin(), true )
            ParticleManager:SetParticleControl(last_particle, 0, chain_rt )
        else
            ParticleManager:SetParticleControlEnt(last_particle, 0, self.parent, PATTACH_ABSORIGIN, "attach_chain", self.parent:GetOrigin(), true )
            ParticleManager:SetParticleControl(last_particle, 0, chain_rt )
        end

        local hook_particle = ParticleManager:CreateParticle("particles/pw/ref_pudge_meathook_chain.vpcf", PATTACH_CUSTOMORIGIN, nil)
        ParticleManager:SetParticleControlEnt( hook_particle, 0, self.parent, PATTACH_POINT_FOLLOW, "attach_chain", self.parent:GetOrigin(), true )
        ParticleManager:SetParticleControl(hook_particle, 1, chain_rt)
        self:AddParticle(hook_particle, false, false, -1, false, false)

        table.insert(self.hook_particles, hook_particle)
    end
end

function modifier_pudge_meat_hook_custom_motion:OnDestroy()
    if not IsServer() then return end
    if self.target == nil and self:GetCaster():IsAlive() then
        print("wwww")
        local dummy = CreateUnitByName("npc_dota_pudge_target_hook", self.parent:GetAbsOrigin(), false, nil, nil, self:GetCaster():GetTeamNumber())
        dummy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_pudge_meat_hook_custom_thinker", {})
        self:GetAbility():SetUpTarget(dummy, true)
    end
    for _, particle in pairs(self.hook_particles) do
        if particle then
            ParticleManager:DestroyParticle(particle, true)
        end
    end
end

modifier_pudge_meat_hook_custom_thinker = class({})
function modifier_pudge_meat_hook_custom_thinker:IsHidden() return true end
function modifier_pudge_meat_hook_custom_thinker:IsPurgable() return false end
function modifier_pudge_meat_hook_custom_thinker:RemoveOnDeath() return false end
function modifier_pudge_meat_hook_custom_thinker:CheckState()
    return 
    {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_OUT_OF_GAME] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

function modifier_pudge_meat_hook_custom_thinker:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_DISABLE_TURNING,
    }
end

function modifier_pudge_meat_hook_custom_thinker:GetModifierDisableTurning()
    return 1
end

modifier_pudge_meat_hook_custom_debuff = class({})
function modifier_pudge_meat_hook_custom_debuff:IsPurgable() return false end
function modifier_pudge_meat_hook_custom_debuff:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_pudge_meat_hook_custom_debuff:IsDebuff() return true end
function modifier_pudge_meat_hook_custom_debuff:RemoveOnDeath() return false end
function modifier_pudge_meat_hook_custom_debuff:IsPurgable() return false end
function modifier_pudge_meat_hook_custom_debuff:OnCreated( params )
    if not IsServer() then return end
    self.origin = self:GetParent():GetAbsOrigin()
    self.particle = params.particle
    self:GetParent():StopSound("Hero_Pudge.AttackHookRetract")
    EmitSoundOn("Hero_Pudge.AttackHookRetract", self:GetParent())
    local damage = self:GetAbility():GetSpecialValueFor("damage")
    if self:GetParent():GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
        ApplyDamage({attacker = self:GetCaster(), victim = self:GetParent(), ability = self:GetAbility(), damage = damage, damage_type = DAMAGE_TYPE_MAGICAL})
        if not self:GetParent():IsHero() and not self:GetParent():IsAncient() and self:GetParent():GetUnitName() ~= "npc_dota_pudge_target_hook" then
            self:GetParent():Kill(self:GetAbility(), self:GetCaster())
        end
    end
    self:StartIntervalThink(0.01)
end

function modifier_pudge_meat_hook_custom_debuff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
    }
end

function modifier_pudge_meat_hook_custom_debuff:GetOverrideAnimation( params )
    return ACT_DOTA_FLAIL
end

function modifier_pudge_meat_hook_custom_debuff:CheckState()
    return
    {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true
    }
end

function modifier_pudge_meat_hook_custom_debuff:OnDestroy()
    if not IsServer() then return end
    StopSoundOn("Hero_Pudge.AttackHookRetract", self:GetParent())
    self:GetParent():EmitSound("Hero_Pudge.AttackHookRetractStop")
    if self.particle then
        ParticleManager:DestroyParticle(self.particle, true)
    end
    if self.damage_modifier and not self.damage_modifier:IsNull() then
        self.damage_modifier:Destroy()
    end
end

function modifier_pudge_meat_hook_custom_debuff:OnIntervalThink()
    if not IsServer() then return end
    if self.projectile_id == nil then return end
    local proj_loc = ProjectileManager:GetTrackingProjectileLocation(self.projectile_id)
    if proj_loc ~= nil and ProjectileManager:IsValidProjectile(self.projectile_id) then
        proj_loc = GetGroundPosition(proj_loc, nil)
        self:GetParent():SetAbsOrigin(proj_loc)
    else
        self:Destroy()
    end
end