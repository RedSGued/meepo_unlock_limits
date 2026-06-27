modifier_invoker_black_hole_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_black_hole_lua_cast_cd", "heroes/invoker/invoker_black_hole_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_invoker_black_hole_lua_thinker", "heroes/invoker/invoker_black_hole_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_black_hole_lua_thinker_pool", "heroes/invoker/invoker_black_hole_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_black_hole_lua()
    local kv = OrbController:GetAbilityKV("invoker_black_hole_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_black_hole_lua_cast_cd")
    if #custom_cd > 0 then
        kv.damage = 150
        kv.damage_min = 50
    end
    CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_black_hole_lua_thinker", kv, self:GetCaster():GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_black_hole_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_black_hole_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_black_hole_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_black_hole_lua_cast_cd")
    if #custom_cd > 0 then
        kv.damage = 150
        kv.damage_min = 50
    end
    CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_black_hole_lua_thinker", kv, self:GetCaster():GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
end

modifier_invoker_black_hole_lua_thinker = class({})
--Classifications template
function modifier_invoker_black_hole_lua_thinker:IsHidden()
    return true
end

function modifier_invoker_black_hole_lua_thinker:IsDebuff()
    return false
end

function modifier_invoker_black_hole_lua_thinker:IsPurgable()
    return false
end

function modifier_invoker_black_hole_lua_thinker:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_black_hole_lua_thinker:IsStunDebuff()
    return false
end

function modifier_invoker_black_hole_lua_thinker:RemoveOnDeath()
    return true
end

function modifier_invoker_black_hole_lua_thinker:DestroyOnExpire()
    return true
end

function modifier_invoker_black_hole_lua_thinker:OnCreated(kv)
    if not IsServer() then
        return
    end
    self:SetDuration(kv.duration, true)
    self.pool_speed = min(kv.pool_speed, 400) * FrameTime()
    self.damage = kv.damage
    self.radius = kv.pool_radius
    self.damage_min = kv.damage_min
    self.max_damage_radius = kv.max_damage_radius

	self.effect_cast = ParticleManager:CreateParticle( "particles/invoker_magicka/attraction/attraction.vpcf", PATTACH_WORLDORIGIN, self:GetCaster() )
	ParticleManager:SetParticleControl( self.effect_cast, 0, self:GetParent():GetOrigin() )
	-- ParticleManager:SetParticleControl( self.effect_cast, 1, Vector( self.radius, 0, 0 ) )
	EmitSoundOnLocationWithCaster( self:GetParent():GetOrigin(), "Hero_Invoker.EMP.Charge", self:GetCaster() )	
    self:AddParticle(self.effect_cast, false, false, -1, false, false)

    self.center = self:GetParent():GetAbsOrigin()
    self:StartIntervalThink(FrameTime())
end

function modifier_invoker_black_hole_lua_thinker:OnIntervalThink()
    if not IsServer() then
        return
    end
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.radius,  DOTA_UNIT_TARGET_TEAM_ENEMY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _,unit in pairs(units) do
        if not unit:IsDebuffImmune() then
            local direction = (unit:GetAbsOrigin() - self.center):Normalized()
            FindClearSpaceForUnit(unit, unit:GetAbsOrigin() - direction * self.pool_speed, false)
        end
        unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_black_hole_lua_thinker_pool", {ceter_x = self.center.x, center_y = self.center.y, center_z = self.center.z})
    end
end

function modifier_invoker_black_hole_lua_thinker:OnDestroy()
    if not IsServer() then
        return
    end
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.radius,  DOTA_UNIT_TARGET_TEAM_ENEMY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _,unit in pairs(units) do
        local dmg = math.max((self.radius - ((self.center - unit:GetAbsOrigin()):Length2D() - self.max_damage_radius)) / self.radius * self.damage, self.damage_min)
        ApplyDamage({
            victim = unit,
            attacker = self:GetCaster(),
            damage = dmg,
            damage_type = DAMAGE_TYPE_MAGICAL,
            damage_flags = 0,
            ability = self:GetAbility()
        })
        local pcf = ParticleManager:CreateParticle("particles/econ/events/coal/coal_projectile_explosion.vpcf", PATTACH_POINT_FOLLOW, unit)
        ParticleManager:SetParticleControl(pcf, 0, unit:GetAbsOrigin())
        ParticleManager:SetParticleControl(pcf, 3, unit:GetAbsOrigin())
        ParticleManager:ReleaseParticleIndex(pcf)
    end
	EmitSoundOnLocationWithCaster( self:GetParent():GetOrigin(), "Hero_Invoker.EMP.Discharge", self:GetCaster() )
end

modifier_invoker_black_hole_lua_thinker_pool = class({})
--Classifications template
function modifier_invoker_black_hole_lua_thinker_pool:GetTexture()
    return "invoker_black_hole_lua"
end

function modifier_invoker_black_hole_lua_thinker_pool:IsHidden()
    return false
end

function modifier_invoker_black_hole_lua_thinker_pool:IsDebuff()
    return true
end

function modifier_invoker_black_hole_lua_thinker_pool:IsPurgable()
    return false
end

function modifier_invoker_black_hole_lua_thinker_pool:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_black_hole_lua_thinker_pool:IsStunDebuff()
    return false
end

function modifier_invoker_black_hole_lua_thinker_pool:RemoveOnDeath()
    return true
end

function modifier_invoker_black_hole_lua_thinker_pool:DestroyOnExpire()
    return true
end

function modifier_invoker_black_hole_lua_thinker_pool:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.center = Vector(kv.ceter_x, kv.center_y, kv.center_z)
    local pcf = ParticleManager:CreateParticle("particles/invoker_magicka/attraction/attraction_pull_debuff.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(pcf, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(pcf, 1, self.center)
    ParticleManager:SetParticleControl(pcf, 4, self.center)
    ParticleManager:SetParticleControl(pcf, 6, Vector(800,0,0))
    self:AddParticle(pcf, false, false, -1, false, false)
    self:StartIntervalThink(0.1)
end

function modifier_invoker_black_hole_lua_thinker_pool:OnRefresh(kv)
    if not IsServer() then
        return
    end
    self:StartIntervalThink(0.1)
end

function modifier_invoker_black_hole_lua_thinker_pool:OnIntervalThink()
    self:Destroy()
end