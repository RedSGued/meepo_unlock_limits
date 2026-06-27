modifier_invoker_chaos_explotion_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_chaos_explotion_lua_cast_cd", "heroes/invoker/invoker_chaos_explotion_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier( "modifier_invoker_chaos_explotion_lua", "heroes/invoker/invoker_chaos_explotion_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_invoker_chaos_explotion_lua_fire", "heroes/invoker/invoker_chaos_explotion_lua", LUA_MODIFIER_MOTION_NONE )

function invoker_invoke_lua:invoker_chaos_explotion_lua()
    local kv = OrbController:GetAbilityKV("invoker_chaos_explotion_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_chaos_explotion_lua_cast_cd")
    if #custom_cd > 0 then
        kv.damage = 30
        kv.fire_damage = 2
        kv.radius = 300
        kv.outgoing_dmg = 0
    end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_chaos_explotion_lua", kv)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_chaos_explotion_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_chaos_explotion_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_chaos_explotion_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_chaos_explotion_lua_cast_cd")
    if #custom_cd > 0 then
        kv.damage = 30
        kv.fire_damage = 2
        kv.radius = 300
        kv.outgoing_dmg = 0
    end
    self.remenant:AddNewModifier(self:GetCaster(), self, "modifier_invoker_chaos_explotion_lua", kv)
end

modifier_invoker_chaos_explotion_lua = class({})
--Classifications template
function modifier_invoker_chaos_explotion_lua:IsHidden()
    return true
end

function modifier_invoker_chaos_explotion_lua:IsDebuff()
    return false
end

function modifier_invoker_chaos_explotion_lua:IsPurgable()
    return false
end

function modifier_invoker_chaos_explotion_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_chaos_explotion_lua:IsStunDebuff()
    return false
end

function modifier_invoker_chaos_explotion_lua:RemoveOnDeath()
    return false
end

function modifier_invoker_chaos_explotion_lua:DestroyOnExpire()
    return true
end

function modifier_invoker_chaos_explotion_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_invoker_chaos_explotion_lua:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.hitted = {}
    self.damage = kv.damage
    self.fire_damage = kv.fire_damage
    self.radius = kv.radius
    self.fire_duration = kv.fire_duration
    self.speed = kv.speed
    self.current_radius = 0
    self.outgoing_dmg = kv.outgoing_dmg
    local blast_pfx = ParticleManager:CreateParticle("particles/invoker_magicka/fire_explosion/fire_explosion.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControlEnt(blast_pfx, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
    ParticleManager:SetParticleControl(blast_pfx, 1, Vector(self.speed, self.speed, 1))
	-- ParticleManager:SetParticleControl(blast_pfx, 1, self:GetParent():GetAbsOrigin())
	self:AddParticle(blast_pfx, false, false, -1, false, false)
    EmitSoundOn("Hero_Lina.DragonSlave", self:GetParent())
    self:StartIntervalThink(0.1)
end

function modifier_invoker_chaos_explotion_lua:OnIntervalThink()
    self.current_radius = self.current_radius + self.speed * 0.1
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.current_radius,  DOTA_UNIT_TARGET_TEAM_ENEMY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, unit in pairs(units) do
        if not self.hitted[unit] then
            self.hitted[unit] = true
            unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_chaos_explotion_lua_fire", {duration = self.fire_duration, fire_damage = self.fire_damage, outgoing_dmg = self.outgoing_dmg})
            ApplyDamage({
                victim = unit,
                attacker = self:GetCaster(),
                damage = self.damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                ability = self:GetAbility()
            })
            local hit_pfx = ParticleManager:CreateParticle("particles/econ/events/fall_2022/shivas/shivas_guard_fall2022_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, unit)
			ParticleManager:SetParticleControl(hit_pfx, 0, unit:GetAbsOrigin())
			ParticleManager:SetParticleControl(hit_pfx, 1, unit:GetAbsOrigin())
			ParticleManager:ReleaseParticleIndex(hit_pfx)
        end
    end
    if self.current_radius >= self.radius then
        self:Destroy()
    end
end

modifier_invoker_chaos_explotion_lua_fire = class({})
--Classifications template
function modifier_invoker_chaos_explotion_lua_fire:GetTexture()
    return "invoker_chaos_explotion_lua"
end

function modifier_invoker_chaos_explotion_lua_fire:IsHidden()
    return false
end

function modifier_invoker_chaos_explotion_lua_fire:IsDebuff()
    return true
end

function modifier_invoker_chaos_explotion_lua_fire:IsPurgable()
    return true
end

function modifier_invoker_chaos_explotion_lua_fire:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_chaos_explotion_lua_fire:IsStunDebuff()
    return false
end

function modifier_invoker_chaos_explotion_lua_fire:RemoveOnDeath()
    return true
end

function modifier_invoker_chaos_explotion_lua_fire:DestroyOnExpire()
    return true
end

function modifier_invoker_chaos_explotion_lua_fire:OnCreated(kv)
    if not IsServer() then
        return
    end
    EmitSoundOn("Hero_Dawnbreaker.Celestial_Hammer.Burn", self:GetParent())
    self.fire_damage = kv.fire_damage
    self.outgoing_dmg = kv.outgoing_dmg
    self:SetHasCustomTransmitterData( true )
    self:SendBuffRefreshToClients()
    self:StartIntervalThink(0.5)
end

function modifier_invoker_chaos_explotion_lua_fire:OnDestroy()
    if not IsServer() then
        return
    end
    StopSoundOn("Hero_Dawnbreaker.Celestial_Hammer.Burn", self:GetParent())
end

function modifier_invoker_chaos_explotion_lua_fire:OnIntervalThink()
    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = self.fire_damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self:GetAbility()
    })
end

function modifier_invoker_chaos_explotion_lua_fire:AddCustomTransmitterData()
    return {
        fire_damage = self.fire_damage,
    }
end

function modifier_invoker_chaos_explotion_lua_fire:HandleCustomTransmitterData( data )
    self.fire_damage = data.fire_damage
end

function modifier_invoker_chaos_explotion_lua_fire:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOOLTIP,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE
    }
end

function modifier_invoker_chaos_explotion_lua_fire:OnTooltip()
    return self.fire_damage
end

function modifier_invoker_chaos_explotion_lua_fire:GetModifierTotalDamageOutgoing_Percentage()
    return -self.outgoing_dmg
end

function modifier_invoker_chaos_explotion_lua_fire:GetEffectName()
    return "particles/units/heroes/hero_huskar/huskar_burning_spear_debuff.vpcf"
end

function modifier_invoker_chaos_explotion_lua_fire:GetEffectAttachType()
    return PATTACH_POINT_FOLLOW
end