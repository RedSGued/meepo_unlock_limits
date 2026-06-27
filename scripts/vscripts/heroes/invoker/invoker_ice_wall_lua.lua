modifier_invoker_ice_wall_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_ice_wall_lua_cast_cd", "heroes/invoker/invoker_ice_wall_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_invoker_ice_wall_lua", "heroes/invoker/invoker_ice_wall_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_ice_wall_lua_slow", "heroes/invoker/invoker_ice_wall_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_ice_wall_lua_slow_root", "heroes/invoker/invoker_ice_wall_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_ice_wall_lua()
    local kv = OrbController:GetAbilityKV("invoker_ice_wall_lua")
    if self:GetCaster():FindAbilityByName("special_bonus_unique_invoker_ice_wall_dps"):GetLevel() > 0 then
        kv.damage_per_second = kv.damage_per_second + 50
    end
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_ice_wall_lua_cast_cd")
    if #custom_cd > 0 then
        kv.slow = -10
        kv.damage_per_second = 5
        kv.duration = 1
    end
    local mod = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_ice_wall_lua", kv)
    local center = self:GetCaster():GetForwardVector() * kv.wall_place_distance + self:GetCaster():GetAbsOrigin()
    local side1 = center + self:GetCaster():GetRightVector() * kv.wall_element_spacing * kv.num_wall_elements / 2
    local side2 = center - self:GetCaster():GetRightVector() * kv.wall_element_spacing * kv.num_wall_elements / 2
    mod:CreateWall(side1, side2)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_ice_wall_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_ice_wall_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_ice_wall_lua")
    if self:GetCaster():FindAbilityByName("special_bonus_unique_invoker_ice_wall_dps"):GetLevel() > 0 then
        kv.damage_per_second = kv.damage_per_second + 50
    end
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_ice_wall_lua_cast_cd")
    if #custom_cd > 0 then
        kv.slow = -10
        kv.damage_per_second = 5
        kv.duration = 1
    end
    local center_main = self:GetCaster():GetForwardVector() * kv.wall_place_distance + self:GetCaster():GetAbsOrigin()
    self.remenant:SetForwardVector((center_main - self.remenant:GetAbsOrigin()):Normalized())
    local mod = self:GetCaster():AddNewModifier(self.remenant, self, "modifier_invoker_ice_wall_lua", kv)
    local center = self.remenant:GetForwardVector() * kv.wall_place_distance + self.remenant:GetAbsOrigin()
    local side1 = center + self:GetCaster():GetRightVector() * kv.wall_element_spacing * kv.num_wall_elements / 2
    local side2 = center - self:GetCaster():GetRightVector() * kv.wall_element_spacing * kv.num_wall_elements / 2
    mod:CreateWall(side1, side2)
end

modifier_invoker_ice_wall_lua = class({})
--Classifications template
function modifier_invoker_ice_wall_lua:IsHidden()
    return true
end

function modifier_invoker_ice_wall_lua:IsDebuff()
    return false
end

function modifier_invoker_ice_wall_lua:IsPurgable()
    return false
end

function modifier_invoker_ice_wall_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_ice_wall_lua:IsStunDebuff()
    return false
end

function modifier_invoker_ice_wall_lua:RemoveOnDeath()
    return false
end

function modifier_invoker_ice_wall_lua:DestroyOnExpire()
    return true
end

function modifier_invoker_ice_wall_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_invoker_ice_wall_lua:OnCreated(kv)
    if not IsServer() then
        return
    end
    self:SetDuration(kv.duration, true)
    self.slow = kv.slow
    self.damage_per_second = kv.damage_per_second
    self.slow_duration = kv.slow_duration
    self.root_damage = kv.root_damage
    self.root_duration = kv.root_duration
    self.wall_element_radius = kv.wall_element_radius + kv.bonus_wall_radius
    EmitSoundOn("Hero_Invoker.IceWall.Cast", self:GetParent())
end

function modifier_invoker_ice_wall_lua:CreateWall(side1, side2)
    self.side1 = side1
    self.side2 = side2

    local ice_wall_particle_effect = ParticleManager:CreateParticle("particles/units/heroes/hero_invoker/invoker_ice_wall.vpcf", PATTACH_ABSORIGIN, self:GetParent())
	ParticleManager:SetParticleControl(ice_wall_particle_effect, 0, self.side1)
	ParticleManager:SetParticleControl(ice_wall_particle_effect, 1, self.side2)
    self:AddParticle(ice_wall_particle_effect, false, false, -1, false, false)

	local ice_wall_particle_effect_b = ParticleManager:CreateParticle("particles/units/heroes/hero_invoker/invoker_ice_wall_b.vpcf", PATTACH_ABSORIGIN, self:GetParent())
	ParticleManager:SetParticleControl(ice_wall_particle_effect_b, 0, self.side1)
	ParticleManager:SetParticleControl(ice_wall_particle_effect_b, 1, self.side2)
    self:AddParticle(ice_wall_particle_effect_b, false, false, -1, false, false)

    self:StartIntervalThink(FrameTime())
end

function modifier_invoker_ice_wall_lua:OnIntervalThink()
    local units = FindUnitsInLine(self:GetCaster():GetTeamNumber(), self.side1, self.side2, nil, self.wall_element_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE)
    for _,unit in pairs(units) do
        unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_ice_wall_lua_slow", {duration = self.slow_duration, slow = self.slow, damage_per_second = self.damage_per_second, root_duration = self.root_duration, root_damage = self.root_damage})
    end
end

modifier_invoker_ice_wall_lua_slow = class({})
--Classifications template
function modifier_invoker_ice_wall_lua_slow:GetTexture()
    return "invoker_ice_wall"
end

function modifier_invoker_ice_wall_lua_slow:IsHidden()
    return false
end

function modifier_invoker_ice_wall_lua_slow:IsDebuff()
    return true
end

function modifier_invoker_ice_wall_lua_slow:IsPurgable()
    return false
end

function modifier_invoker_ice_wall_lua_slow:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_ice_wall_lua_slow:IsStunDebuff()
    return false
end

function modifier_invoker_ice_wall_lua_slow:RemoveOnDeath()
    return true
end

function modifier_invoker_ice_wall_lua_slow:DestroyOnExpire()
    return true
end

function modifier_invoker_ice_wall_lua_slow:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.counter = 0
    self.slow = kv.slow
    self.damage_per_second = kv.damage_per_second
    self.root_duration = kv.root_duration
    self.root_damage = kv.root_damage
    self:StartIntervalThink(1)
end

function modifier_invoker_ice_wall_lua_slow:OnIntervalThink()
    if self:GetRemainingTime() > 1 then
        self.counter = self.counter + 1
        if self.counter == 3 and self:GetCaster():HasShard() and self:GetCaster():GetHeroFacetID() == 3 then
            self.counter = 0
            ApplyDamage({
                victim = self:GetParent(),
                attacker = self:GetCaster(),
                damage = self.root_damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                damage_flags = 0,
                ability = self:GetAbility()
            })
            self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_ice_wall_lua_slow_root", {duration = 1.5})
        end
        ApplyDamage({
            victim = self:GetParent(),
            attacker = self:GetCaster(),
            damage = self.damage_per_second,
            damage_type = DAMAGE_TYPE_MAGICAL,
            damage_flags = 0,
            ability = self:GetAbility()
        })
    end
end

function modifier_invoker_ice_wall_lua_slow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_invoker_ice_wall_lua_slow:GetModifierMoveSpeedBonus_Percentage()
    return not self:GetParent():IsDebuffImmune() and self.slow or 0
end

modifier_invoker_ice_wall_lua_slow_root = class({})
function modifier_invoker_ice_wall_lua_slow_root:IsHidden() return false end
function modifier_invoker_ice_wall_lua_slow_root:IsDebuff() return true end
function modifier_invoker_ice_wall_lua_slow_root:IsPurgable() return true end
function modifier_invoker_ice_wall_lua_slow_root:IsPurgeException() return false end
function modifier_invoker_ice_wall_lua_slow_root:IsStunDebuff() return false end
function modifier_invoker_ice_wall_lua_slow_root:RemoveOnDeath() return true end
function modifier_invoker_ice_wall_lua_slow_root:DestroyOnExpire() return true end

function modifier_invoker_ice_wall_lua_slow_root:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = true,
    }
end
