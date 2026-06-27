modifier_zuus_arc_lightning_lua_static_electricity = modifier_zuus_arc_lightning_lua_static_electricity or class({})

function modifier_zuus_arc_lightning_lua_static_electricity:IsPurgable() return true end
function modifier_zuus_arc_lightning_lua_static_electricity:IsPurgeException() return true end
function modifier_zuus_arc_lightning_lua_static_electricity:RemoveOnDeath() return false end
function modifier_zuus_arc_lightning_lua_static_electricity:IsHidden() return false end

function modifier_zuus_arc_lightning_lua_static_electricity:OnCreated(data)
    if not IsServer() then return end
    self:SetStackCount(self:GetStackCount() + 1)
    
    self:ChangeParticle()
    local counter_bg = ParticleManager:CreateParticle("particles/units/heroes/hero_zuus/zuus_static_electricity_counter_stack.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    self:AddParticle(counter_bg, false, false, -1, false, true)
    
    local tazer = ParticleManager:CreateParticle("particles/units/heroes/hero_zuus/zuus_static_electricity_ambient.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(tazer, 1, Vector(400, 0, 0))
    ParticleManager:SetParticleControl(tazer, 2, Vector(255, 21, 254))
    self:AddParticle(tazer, false, false, -1, false, false)
    
end

function modifier_zuus_arc_lightning_lua_static_electricity:OnRefresh(data)
    if not IsServer() then return end
    self:SetStackCount(self:GetStackCount() + 1)
    self:ChangeParticle()
end

function modifier_zuus_arc_lightning_lua_static_electricity:ChangeParticle()
    if self.particle then
        ParticleManager:DestroyParticle(self.particle, true)
    end
    local stacks = self:GetStackCount()
    local length = #tostring(stacks)

    self.particle = ParticleManager:CreateParticle("particles/units/heroes/hero_zuus/zuus_static_electricity_stack.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(self.particle, 1, Vector(0, stacks, 0))
    ParticleManager:SetParticleControl(self.particle, 2, Vector(length, 0, 0))
end


function modifier_zuus_arc_lightning_lua_static_electricity:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_zuus_arc_lightning_lua_static_electricity:CustomOnAttackLanded(event)
    local target = event.target
    local attacker = event.attacker
    if target == self:GetParent() and attacker:IsRealHero() and not attacker:IsInvulnerable() then
        local ability = self:GetAbility()
        local damage = ability:GetSpecialValueFor("arc_damage")
        local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_zuus/zuus_arc_lightning.vpcf", PATTACH_POINT_FOLLOW, target)
        ParticleManager:SetParticleControlEnt(particle, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(), false)
        ParticleManager:SetParticleControlEnt(particle, 1, attacker, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(), false)
        ParticleManager:ReleaseParticleIndex(particle)
        ApplyDamage({
            victim = attacker,
            attacker = target,
            damage = damage * self:GetStackCount(),
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self
        })
        self:Destroy()
    end
end

function modifier_zuus_arc_lightning_lua_static_electricity:OnDestroy()
    if not IsServer() then return end
    if self.particle then
        ParticleManager:DestroyParticle(self.particle, true)
    end
end