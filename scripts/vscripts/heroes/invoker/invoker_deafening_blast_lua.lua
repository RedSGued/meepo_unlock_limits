modifier_invoker_deafening_blast_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_deafening_blast_lua_cast_cd", "heroes/invoker/invoker_deafening_blast_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier( "modifier_invoker_deafening_blast_lua", "heroes/invoker/invoker_deafening_blast_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_invoker_deafening_blast_lua_disarm", "heroes/invoker/invoker_deafening_blast_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_invoker_deafening_blast_lua_knockback", "heroes/invoker/invoker_deafening_blast_lua", LUA_MODIFIER_MOTION_NONE )

function invoker_invoke_lua:invoker_deafening_blast_lua()
    local kv = OrbController:GetAbilityKV("invoker_deafening_blast_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_deafening_blast_lua_cast_cd")
    if #custom_cd > 0 then
        kv.damage = 50
        kv.knockback_duration = 0.2
        kv.disarm_duration = 0.2
    end
    local check_mod = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_deafening_blast_lua_cast_cd", {duration = kv.AbilityCooldown})
    check_mod.hits = {}
    local direction = (self:GetCaster():GetCursorPosition() - self:GetCaster():GetAbsOrigin()):Normalized()
    local npc = CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_deafening_blast_lua", kv, self:GetCaster():GetAbsOrigin(), self:GetCaster():GetTeamNumber(), false)
    local mod = npc:FindModifierByName("modifier_invoker_deafening_blast_lua")
    npc:SetAbsOrigin(npc:GetAbsOrigin() + direction * 125)
    mod.pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_invoker/invoker_deafening_blast.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(mod.pcf, 0, self:GetCaster():GetAbsOrigin())
    ParticleManager:SetParticleControl(mod.pcf, 1, direction * kv.travel_distance)
    mod:AddParticle(mod.pcf, false, false, -1, false, false)
    mod.direction = direction
    mod.check_mod = check_mod
    if self:GetCaster():FindAbilityByName("special_bonus_unique_invoker_2"):GetLevel() > 0 then
        for i=1,11 do 
            local direction = RotatePosition(Vector(0,0,0), QAngle(0, 30*i, 0), direction)
            local npc = CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_deafening_blast_lua", kv, self:GetCaster():GetAbsOrigin(), self:GetCaster():GetTeamNumber(), false)
            local mod = npc:FindModifierByName("modifier_invoker_deafening_blast_lua")
            npc:SetAbsOrigin(npc:GetAbsOrigin() + direction * 125)
            mod.pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_invoker/invoker_deafening_blast.vpcf", PATTACH_WORLDORIGIN, nil)
            ParticleManager:SetParticleControl(mod.pcf, 0, self:GetCaster():GetAbsOrigin())
            ParticleManager:SetParticleControl(mod.pcf, 1, direction * kv.travel_distance)
            mod:AddParticle(mod.pcf, false, false, -1, false, false)
            mod.direction = direction
            mod.check_mod = check_mod
        end
    end
end

function invoker_invoke_lua:invoker_deafening_blast_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_deafening_blast_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_deafening_blast_lua_cast_cd")
    if #custom_cd > 0 then
        kv.damage = 50
        kv.knockback_duration = 0.2
        kv.disarm_duration = 0.2
    end
    local check_mod = self.remenant:AddNewModifier(self:GetCaster(), self, "modifier_invoker_deafening_blast_lua_cast_cd", {duration = kv.AbilityCooldown})
    check_mod.hits = {}
    local direction = (self:GetCaster():GetCursorPosition() - self.remenant:GetAbsOrigin()):Normalized()
    local npc = CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_deafening_blast_lua", kv, self.remenant:GetAbsOrigin(), self:GetCaster():GetTeamNumber(), false)
    local mod = npc:FindModifierByName("modifier_invoker_deafening_blast_lua")
    npc:SetAbsOrigin(npc:GetAbsOrigin() + direction * 125)
    mod.pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_invoker/invoker_deafening_blast.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(mod.pcf, 0, self.remenant:GetAbsOrigin())
    ParticleManager:SetParticleControl(mod.pcf, 1, direction * kv.travel_distance)
    mod:AddParticle(mod.pcf, false, false, -1, false, false)
    mod.direction = direction
    mod.check_mod = check_mod
    if self:GetCaster():FindAbilityByName("special_bonus_unique_invoker_2"):GetLevel() > 0 then
        for i=1,11 do 
            local direction = RotatePosition(Vector(0,0,0), QAngle(0, 30*i, 0), direction)
            local npc = CreateModifierThinker(self.remenant, self, "modifier_invoker_deafening_blast_lua", kv, self.remenant:GetAbsOrigin(), self:GetCaster():GetTeamNumber(), false)
            local mod = npc:FindModifierByName("modifier_invoker_deafening_blast_lua")
            npc:SetAbsOrigin(npc:GetAbsOrigin() + direction * 125)
            mod.pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_invoker/invoker_deafening_blast.vpcf", PATTACH_WORLDORIGIN, nil)
            ParticleManager:SetParticleControl(mod.pcf, 0, self.remenant:GetAbsOrigin())
            ParticleManager:SetParticleControl(mod.pcf, 1, direction * kv.travel_distance)
            mod:AddParticle(mod.pcf, false, false, -1, false, false)
            mod.direction = direction
            mod.check_mod = check_mod
        end
    end
end

modifier_invoker_deafening_blast_lua = class({})
--Classifications template
function modifier_invoker_deafening_blast_lua:IsHidden()
    return true
end

function modifier_invoker_deafening_blast_lua:IsDebuff()
    return false
end

function modifier_invoker_deafening_blast_lua:IsPurgable()
    return false
end

function modifier_invoker_deafening_blast_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_deafening_blast_lua:IsStunDebuff()
    return false
end

function modifier_invoker_deafening_blast_lua:RemoveOnDeath()
    return false
end

function modifier_invoker_deafening_blast_lua:DestroyOnExpire()
    return true
end

function modifier_invoker_deafening_blast_lua:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.travel_distance = kv.travel_distance
    self.travel_speed = kv.travel_speed
    self.radius_start = kv.radius_start
    self.radius_end = kv.radius_end
    self.damage = kv.damage
    self.knockback_duration = kv.knockback_duration
    self.disarm_duration = kv.disarm_duration

    self:SetDuration(self.travel_distance / self.travel_speed , true)
    self.radius_current = kv.radius_start
    self.move_frame = self.travel_distance / self.travel_speed / FrameTime()
    self.radius_increase_frame = (self.travel_distance / self.travel_speed) / (self.radius_end - self.radius_start) / FrameTime()
    if self:GetAbility().remenant then
        EmitSoundOnLocationWithCaster(self:GetAbility().remenant:GetAbsOrigin(), "Hero_Invoker.DeafeningBlast", self:GetCaster())
    end
    EmitSoundOnLocationWithCaster(self:GetCaster():GetAbsOrigin(), "Hero_Invoker.DeafeningBlast", self:GetCaster())


    
    self:StartIntervalThink(FrameTime())
end

function modifier_invoker_deafening_blast_lua:OnIntervalThink()
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.radius_current, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, unit in pairs(units) do
        if not self.check_mod.hits[unit] then
            self.check_mod.hits[unit] = true
            EmitSoundOn("Hero_Invoker.DeafeningBlast.Target", unit)
            ApplyDamage({
                victim = unit,
                attacker = self:GetCaster(),
                damage = self.damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                ability = self:GetAbility()
            })
            local mod = unit:FindModifierByName("modifier_invoker_deafening_blast_lua_disarm")
            if not mod then
                unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_deafening_blast_lua_disarm", { duration = self.disarm_duration })
            end
            local mod = unit:FindModifierByName("modifier_invoker_deafening_blast_lua_knockback")
            if not mod then
                unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_deafening_blast_lua_knockback", { duration = self.knockback_duration })
            end
        end
    end
    self:GetParent():SetAbsOrigin(self:GetParent():GetAbsOrigin() + self.direction * self.move_frame)
    self.radius_current = self.radius_current + self.radius_increase_frame
end

function modifier_invoker_deafening_blast_lua:OnDestroy()
    if not IsServer() then
        return
    end
    UTIL_Remove(self:GetParent())
end

modifier_invoker_deafening_blast_lua_disarm = class({})

function modifier_invoker_deafening_blast_lua_disarm:GetTexture()
    return "invoker_deafening_blast"
end

function modifier_invoker_deafening_blast_lua_disarm:IsHidden() 		
    return false 
end

function modifier_invoker_deafening_blast_lua_disarm:IsDebuff() 		
    return true  
end

function modifier_invoker_deafening_blast_lua_disarm:IsPurgable() 		
    return false 
end

function modifier_invoker_deafening_blast_lua_disarm:GetEffectName() 	
    return "particles/units/heroes/hero_invoker/invoker_deafening_blast_disarm_debuff.vpcf" 
end

function modifier_invoker_deafening_blast_lua_disarm:GetEffectAttachType() 	
    return PATTACH_OVERHEAD_FOLLOW
end

function modifier_invoker_deafening_blast_lua_disarm:CheckState()
    return {
        [MODIFIER_STATE_DISARMED] = not self:GetParent():IsDebuffImmune()
    }
end

modifier_invoker_deafening_blast_lua_knockback = class({})

function modifier_invoker_deafening_blast_lua_knockback:GetTexture()
    return "invoker_deafening_blast"
end

function modifier_invoker_deafening_blast_lua_knockback:IsHidden() 
    return false 
end

function modifier_invoker_deafening_blast_lua_knockback:IsDebuff() 	
    return true  
end

function modifier_invoker_deafening_blast_lua_knockback:IsPurgable() 	
    return false 
end

function modifier_invoker_deafening_blast_lua_knockback:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = not self:GetParent():IsDebuffImmune(),
    }
end

function modifier_invoker_deafening_blast_lua_knockback:GetOverrideAnimation()
    return ACT_DOTA_DISABLED
end

function modifier_invoker_deafening_blast_lua_knockback:OnCreated(kv)
    if IsServer() then 
        self.knockback_effect = ParticleManager:CreateParticle("particles/units/heroes/hero_invoker/invoker_deafening_blast_knockback_debuff.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
        self.knockback_direction = (self:GetParent():GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Normalized() 
        self.knockback_speed = 6
        if self:GetParent():IsDebuffImmune() then
            self:StartIntervalThink(FrameTime())
        end

        local arc = self:GetParent():AddNewModifier(self:GetCaster(),self,"modifier_generic_arc_lua",{
            dir_x = self.knockback_direction.x,
            dir_y = self.knockback_direction.y,
            speed = 200,
            fix_end = false,
            duration = self:GetDuration(),
        })
    end
end

function modifier_invoker_deafening_blast_lua_knockback:OnIntervalThink()
    if self:GetParent():IsDebuffImmune() then return end
    local arc = self:GetParent():AddNewModifier(self:GetCaster(),self,"modifier_generic_arc_lua",{
        dir_x = self.knockback_direction.x,
        dir_y = self.knockback_direction.y,
        speed = 200,
        fix_end = false,
        duration = self:GetRemainingTime(),
    })
end

function modifier_invoker_deafening_blast_lua_knockback:OnRemoved()
    if IsServer() then
        ParticleManager:DestroyParticle(self.knockback_effect, false)
    end
end