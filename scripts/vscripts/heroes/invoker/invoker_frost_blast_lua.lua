modifier_invoker_frost_blast_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_frost_blast_lua_cast_cd", "heroes/invoker/invoker_frost_blast_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier( "modifier_invoker_frost_blast_lua", "heroes/invoker/invoker_frost_blast_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_invoker_frost_blast_lua_freeze", "heroes/invoker/invoker_frost_blast_lua", LUA_MODIFIER_MOTION_NONE )

function invoker_invoke_lua:invoker_frost_blast_lua()
    local kv = OrbController:GetAbilityKV("invoker_frost_blast_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_frost_blast_lua_cast_cd")
    if #custom_cd > 0 then
        kv.damage = 30
        kv.freeze_duration = 0.3
        kv.radius = 300
    end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_frost_blast_lua", kv)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_frost_blast_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_frost_blast_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_frost_blast_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_frost_blast_lua_cast_cd")
    if #custom_cd > 0 then
        kv.damage = 30
        kv.freeze_duration = 0.3
        kv.radius = 300
    end
    self.remenant:AddNewModifier(self:GetCaster(), self, "modifier_invoker_frost_blast_lua", kv)
end

modifier_invoker_frost_blast_lua = class({})
--Classifications template
function modifier_invoker_frost_blast_lua:IsHidden()
    return true
end

function modifier_invoker_frost_blast_lua:IsDebuff()
    return false
end

function modifier_invoker_frost_blast_lua:IsPurgable()
    return false
end

function modifier_invoker_frost_blast_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_frost_blast_lua:IsStunDebuff()
    return false
end

function modifier_invoker_frost_blast_lua:RemoveOnDeath()
    return false
end

function modifier_invoker_frost_blast_lua:DestroyOnExpire()
    return true
end

function modifier_invoker_frost_blast_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_invoker_frost_blast_lua:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.hitted = {}
    self.damage = kv.damage
    self.radius = kv.radius
    self.freeze_duration = kv.freeze_duration
    self.speed = kv.speed
    self.current_radius = 0
    local blast_pfx = ParticleManager:CreateParticle("particles/invoker_magicka/ice_explosion/ice_explosion.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControlEnt(blast_pfx, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
    ParticleManager:SetParticleControl(blast_pfx, 1, Vector(self.speed, self.speed, 0.3))
	self:AddParticle(blast_pfx, false, false, -1, false, false)
    EmitSoundOn("Hero_Winter_Wyvern.SplinterBlast.Target", self:GetParent())
    self:StartIntervalThink(0.1)
end

function modifier_invoker_frost_blast_lua:OnDestroy()
    if not IsServer() then
        return
    end
end

function modifier_invoker_frost_blast_lua:OnIntervalThink()
    self.current_radius = self.current_radius + self.speed * 0.1
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.current_radius,  DOTA_UNIT_TARGET_TEAM_ENEMY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, unit in pairs(units) do
        if not self.hitted[unit] then
            self.hitted[unit] = true
            unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_frost_blast_lua_freeze", {duration = self.freeze_duration})
            ApplyDamage({
                victim = unit,
                attacker = self:GetCaster(),
                damage = self.damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                ability = self:GetAbility()
            })
        end
    end
    if self.current_radius > self.radius then
        self:Destroy()
    end
end

modifier_invoker_frost_blast_lua_freeze = class({})
--Classifications template
function modifier_invoker_frost_blast_lua_freeze:GetTexture()
    return "invoker_frost_blast_lua"
end

function modifier_invoker_frost_blast_lua_freeze:IsHidden()
    return false
end

function modifier_invoker_frost_blast_lua_freeze:IsDebuff()
    return true
end

function modifier_invoker_frost_blast_lua_freeze:IsPurgable()
    return true
end

function modifier_invoker_frost_blast_lua_freeze:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_frost_blast_lua_freeze:IsStunDebuff()
    return false
end

function modifier_invoker_frost_blast_lua_freeze:RemoveOnDeath()
    return true
end

function modifier_invoker_frost_blast_lua_freeze:DestroyOnExpire()
    return true
end

function modifier_invoker_frost_blast_lua_freeze:OnCreated()
    if not IsServer() then
        return
    end
    EmitSoundOn( "hero_Crystal.frostbite", self:GetParent() )
end

function modifier_invoker_frost_blast_lua_freeze:OnDestroy()
    if not IsServer() then
        return
    end
    StopSoundOn( "hero_Crystal.frostbite.stop", self:GetParent() )
end

function modifier_invoker_frost_blast_lua_freeze:CheckState()
    return {
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_INVISIBLE] = false,
    }
end

function modifier_invoker_frost_blast_lua_freeze:GetEffectName()
	return "particles/units/heroes/hero_crystalmaiden/maiden_frostbite_buff.vpcf"
end

function modifier_invoker_frost_blast_lua_freeze:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end