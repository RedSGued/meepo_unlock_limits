LinkLuaModifier("modifier_ball_lightning_mana_refund", "heroes/storm_spirit/storm_spirit_ball_lightning_lua/modifier_ball_lightning_mana_refund", LUA_MODIFIER_MOTION_HORIZONTAL)

modifier_ball_lightning_movement = modifier_ball_lightning_movement or class({})

function modifier_ball_lightning_movement:IsPurgable() return false end
function modifier_ball_lightning_movement:IsPurgeException() return false end
function modifier_ball_lightning_movement:RemoveOnDeath() return true end

function modifier_ball_lightning_movement:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true
    }
end

function modifier_ball_lightning_movement:OnCreated(data)
    if not IsServer() then return end

    
    local parent = self:GetParent()
    parent:EmitSound("Hero_StormSpirit.BallLightning.Loop")
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_stormspirit/stormspirit_ball_lightning.vpcf", PATTACH_POINT_FOLLOW, parent)
    ParticleManager:SetParticleControlEnt(particle, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), false)
    ParticleManager:SetParticleControlEnt(particle, 1, parent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0, 0, 0), false)
    self:AddParticle(particle, false, false, -1, false, false)
    parent:StartGesture(ACT_DOTA_OVERRIDE_ABILITY_4)
    local start_pos = parent:GetAbsOrigin()
    start_pos.z = 0
    local ability = self:GetAbility()
    local motion_controller = self:ApplyHorizontalMotionController()
    if not motion_controller then
        self:Destroy()
        return 
    end
    self.end_pos = ability:GetCursorPosition()
    self.end_pos.z = 0
    self.is_upgraded = data.is_upgraded == 1
    self.move_speed = ability:GetSpecialValueFor("ball_lightning_move_speed")
    self.velocity = self.move_speed * (self.end_pos - start_pos):Normalized()
    self.distance = 0
    self.enemies_damaged = {}
    self.remnant_spawn_distance = ability:GetSpecialValueFor("spawn_static_remnants")
end

function modifier_ball_lightning_movement:UpdateHorizontalMotion(parent, dt)
    if not IsServer() then 
        return 
    end
    local mod_ability = self:GetAbility()
    local distance = self.move_speed * dt

    local mana_cost_base = mod_ability:GetSpecialValueFor("ball_lightning_travel_cost_base")
    local mana_cost_percentage = mod_ability:GetSpecialValueFor("ball_lightning_travel_cost_percent")
    local mana_cost = distance / 100 * (mana_cost_base + mana_cost_percentage / 100 * parent:GetMaxMana())
    local cur_mana = parent:GetMana()
    
    if mana_cost > cur_mana then 
        parent:RemoveHorizontalMotionController(self)
        self:Destroy()
        return 
    end
    parent:SetMana(max(1, parent:GetMana() - mana_cost))

    local cur_origin = parent:GetAbsOrigin()
    local new_origin = cur_origin + self.velocity * dt
    new_origin.z = GetGroundHeight(new_origin, nil)
    if (self.end_pos - cur_origin):Length2D() < (new_origin - cur_origin):Length2D() then
        new_origin = self.end_pos
    end
    local radius = mod_ability:GetSpecialValueFor("ball_lightning_aoe")
    self.distance = self.distance + distance
    self.remnant_distance_cache = (self.remnant_distance_cache or 0) + distance
    if self.remnant_spawn_distance > 0 and self.remnant_distance_cache >= self.remnant_spawn_distance then
        parent:SetCursorPosition(cur_origin)
        parent:GetAbilityByIndex(0):OnSpellStart()
        self.remnant_distance_cache = self.remnant_distance_cache - self.remnant_spawn_distance
    end
    local ability_damage = mod_ability:GetSpecialValueFor("ability_damage")
    local damage = self.distance / 100 * ability_damage

    GridNav:DestroyTreesAroundPoint( cur_origin, radius, false )

    local enemies = FindUnitsInLine(
        parent:GetTeamNumber(), cur_origin, new_origin, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS , 0
    )

    for _, enemy in pairs(enemies) do
        local ent_index = enemy:GetEntityIndex()
        if self.enemies_damaged[ent_index] then goto continue end
        
        self.enemies_damaged[ent_index] = true
        ApplyDamage({
            victim = enemy,
            attacker = parent,
            damage = damage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = mod_ability
        })

        ::continue::
    end

    parent:SetAbsOrigin(new_origin)
end

function modifier_ball_lightning_movement:OnHorizontalMotionInterrupted()
    if not IsServer() then return end
    self:Destroy()
end

function modifier_ball_lightning_movement:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    parent:RemoveGesture(ACT_DOTA_OVERRIDE_ABILITY_4)
    Timers:CreateTimer(FrameTime(), function()
        parent:StopSound("Hero_StormSpirit.BallLightning.Loop")
    end)
    if self:GetRemainingTime() == 0 then
        self:GetParent():SetAbsOrigin(self.end_pos)
    end
    if self.is_upgraded then
        parent:AddNewModifier(parent, self:GetAbility(), "modifier_ball_lightning_mana_refund", {duration = self:GetAbility():GetSpecialValueFor("mana_refund_time")})
    end
end