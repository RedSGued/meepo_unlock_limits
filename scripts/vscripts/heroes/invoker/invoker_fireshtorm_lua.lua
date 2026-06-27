modifier_invoker_fireshtorm_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_fireshtorm_lua_cast_cd", "heroes/invoker/invoker_fireshtorm_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_invoker_fireshtorm_lua_thinker", "heroes/invoker/invoker_fireshtorm_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_fireshtorm_lua()
    local kv = OrbController:GetAbilityKV("invoker_fireshtorm_lua")
	local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_fireshtorm_lua_cast_cd")
    kv.duration = kv.duration + 0.6
    if #custom_cd > 0 then
        kv.damage = 10
    end
    CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_fireshtorm_lua_thinker", kv, self:GetCaster():GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_fireshtorm_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_fireshtorm_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_fireshtorm_lua")
	local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_fireshtorm_lua_cast_cd")
    kv.duration = kv.duration + 0.6
    if #custom_cd > 0 then
        kv.damage = 10
    end
    CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_fireshtorm_lua_thinker", kv, self:GetCaster():GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
end

modifier_invoker_fireshtorm_lua_thinker = class({})
--Classifications template
function modifier_invoker_fireshtorm_lua_thinker:IsHidden()
    return true
end

function modifier_invoker_fireshtorm_lua_thinker:IsDebuff()
    return false
end

function modifier_invoker_fireshtorm_lua_thinker:IsPurgable()
    return false
end

function modifier_invoker_fireshtorm_lua_thinker:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_fireshtorm_lua_thinker:IsStunDebuff()
    return false
end

function modifier_invoker_fireshtorm_lua_thinker:RemoveOnDeath()
    return true
end

function modifier_invoker_fireshtorm_lua_thinker:DestroyOnExpire()
    return true
end

function modifier_invoker_fireshtorm_lua_thinker:OnCreated(kv)
    if not IsServer() then
        return
    end
    self:SetDuration(kv.duration, true)
    self.radius = kv.radius
    self.damage = kv.damage
    self.explotion_radius = kv.explotion_radius
    self.quartal = 0
    local pcf = ParticleManager:CreateParticle("particles/invoker_magicka/meteor_rain/meteor_rain_aoe_range.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl( pcf, 0, self:GetParent():GetOrigin() )
	ParticleManager:SetParticleControl( pcf, 1, Vector( self.radius, 0, 0 ) )
    self:AddParticle(pcf, false, false, -1, false, false)

    self:StartIntervalThink(0.2)
end

function modifier_invoker_fireshtorm_lua_thinker:OnDestroy()
    if not IsServer() then
        return
    end
    UTIL_Remove(self:GetParent())
end

function modifier_invoker_fireshtorm_lua_thinker:OnIntervalThink()
    if self:GetRemainingTime() < 0.6 then
        return
    end
    self.quartal = self.quartal+1
	if self.quartal>3 then self.quartal = 0 end

	local a = RandomInt(0,90) + self.quartal*90
	local r = RandomInt(100,self.radius)
	local point = Vector( math.cos(a), math.sin(a), 0 ):Normalized() * r

	point = self:GetParent():GetOrigin() + point
    
    local effect_cast = ParticleManager:CreateParticle( "particles/invoker_magicka/meteor_rain/meteor_rain_meteors.vpcf", PATTACH_WORLDORIGIN, nil )
	ParticleManager:SetParticleControl( effect_cast, 0, point )
	ParticleManager:ReleaseParticleIndex( effect_cast )
    if self.quartal % 2 == 0 then
        EmitSoundOnLocationWithCaster( point, "Hero_Huskar.Burning_Spear.Cast", self:GetParent() )
    end
    Timers:CreateTimer(0.6,function()
    EmitSoundOnLocationWithCaster( point, "Hero_Phoenix.FireSpirits.ProjectileHit", self:GetParent() )
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), point, nil, self.explotion_radius,  DOTA_UNIT_TARGET_TEAM_ENEMY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
        for _, unit in pairs(units) do
            ApplyDamage({
                victim = unit,
                attacker = self:GetCaster(),
                damage = self.damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                damage_flags = 0,
                ability = self:GetAbility()
            })
        end
    end)
end