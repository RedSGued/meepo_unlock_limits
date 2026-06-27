modifier_spirit_breaker_greater_bash_lua_phantom = modifier_spirit_breaker_greater_bash_lua_phantom or class({})
function modifier_spirit_breaker_greater_bash_lua_phantom:IsPurgable() return false end
function modifier_spirit_breaker_greater_bash_lua_phantom:IsPurgeException() return false end
function modifier_spirit_breaker_greater_bash_lua_phantom:RemoveOnDeath() return true end
function modifier_spirit_breaker_greater_bash_lua_phantom:IsHidden() return true end

function modifier_spirit_breaker_greater_bash_lua_phantom:OnCreated(data)
    if not IsServer() then return end
    local caster = self:GetCaster()

    self.enemy = caster:GetCursorCastTarget()
    self.time = 0
    self.sound_time = 0
    self.interval = 1/144
    self:StartIntervalThink(self.interval)

    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_spirit_breaker/spirit_breaker_phantom.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:SetParticleControlEnt(particle, 0, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(), false)
    ParticleManager:SetParticleControlEnt(particle, 1, caster, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(), false)
    ParticleManager:SetParticleControlEnt(particle, 2, self.enemy, PATTACH_ABSORIGIN_FOLLOW, "", Vector(), false)
    self:AddParticle(particle, false, false, -1, false, false)

    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_spirit_breaker/spirit_breaker_charge_target.vpcf", PATTACH_OVERHEAD_FOLLOW, self.enemy)
    self:AddParticle(particle, false, false, -1, false, true)
end

function modifier_spirit_breaker_greater_bash_lua_phantom:OnIntervalThink()
    if not IsServer() then return end
    if not self.enemy:IsAlive() then 
        self:Destroy()
        return 
    end
    local parent = self:GetParent()
    
    if self.sound_time <= 0 then
        parent:EmitSound("Hero_Spirit_Breaker.Charge.Footsteps")
        self.sound_time = 0.4
    end
    self.speed = min(math.pow(2, self.time) * 100, 2000)
    self.time = self.time + self.interval
    self.sound_time = self.sound_time - self.interval
    local cur_origin = parent:GetAbsOrigin()
    local enemy_origin = self.enemy:GetAbsOrigin()
    
    AddFOWViewer(parent:GetTeamNumber(), enemy_origin, 250, FrameTime(), true)
    
    local dVector = enemy_origin - cur_origin
    local distance = dVector:Length2D()
    if distance <= (self.enemy:GetHullRadius() + parent:GetHullRadius()) / 2 then
        self:Destroy()
        return
    end
    local direction = dVector:Normalized()
    local new_origin = cur_origin + direction * self.speed * self.interval
    AddFOWViewer(parent:GetTeamNumber(), new_origin, 250, FrameTime(), true)
    new_origin.z = GetGroundHeight(new_origin, parent)
    parent:SetAbsOrigin(new_origin)
end

function modifier_spirit_breaker_greater_bash_lua_phantom:CheckState()
    return{
        [MODIFIER_STATE_INVULNERABLE] = true,
    }
end

function modifier_spirit_breaker_greater_bash_lua_phantom:OnDestroy()
    if not IsServer() then return end
    if self.enemy:IsAlive() then
        local parent = self:GetParent()
        local sourcePos = parent:GetAbsOrigin()
        local ability = self:GetAbility()
        local duration = ability:GetSpecialValueFor("duration") * (1 - self.enemy:GetStatusResistance())
        local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_spirit_breaker/spirit_breaker_greater_bash.vpcf", PATTACH_POINT_FOLLOW, self.enemy)
        ParticleManager:SetParticleControlEnt(particle, 0, self.enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(), false)
        ParticleManager:ReleaseParticleIndex(particle)
        ApplyDamage({
            victim = self.enemy,
            attacker = self:GetCaster(),
            damage = self.speed * ability:GetSpecialValueFor("damage") / 100,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = ability,
        })
        self.enemy:EmitSound("Hero_Spirit_Breaker.Charge.Impact")
        self.enemy:AddNewModifier(parent, ability, "modifier_knockback", {
            duration = duration * (1 - self.enemy:GetStatusResistance()),
            should_stun = 1,
            center_x = sourcePos.x,
            center_y = sourcePos.y,
            center_z = sourcePos.z
        })
    end
    UTIL_Remove(parent)
end