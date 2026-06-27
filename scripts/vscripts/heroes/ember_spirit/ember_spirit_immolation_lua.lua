LinkLuaModifier("modifier_ember_spirit_immolation_lua", "heroes/ember_spirit/ember_spirit_immolation_lua", 0)
LinkLuaModifier("modifier_ember_spirit_immolation_lua_burn", "heroes/ember_spirit/ember_spirit_immolation_lua", 0)

ember_spirit_immolation_lua = ember_spirit_immolation_lua or class({})

function ember_spirit_immolation_lua:GetIntrinsicModifierName()
    return "modifier_ember_spirit_immolation_lua"
end

function ember_spirit_immolation_lua:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_ember_spirit/ember_spirit_smolder_fix.vpcf", context)
end

modifier_ember_spirit_immolation_lua = modifier_ember_spirit_immolation_lua or class({})
function modifier_ember_spirit_immolation_lua:IsPurgable() return false end
function modifier_ember_spirit_immolation_lua:IsPurgeException() return false end
function modifier_ember_spirit_immolation_lua:RemoveOnDeath() return false end
function modifier_ember_spirit_immolation_lua:IsHidden() return true end

function modifier_ember_spirit_immolation_lua:OnCreated()
    if not IsServer() then return end
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    self:CreateParticle()
end

function modifier_ember_spirit_immolation_lua:CreateParticle()
    if self.particle then
        ParticleManager:DestroyParticle(self.particle, false)
        ParticleManager:ReleaseParticleIndex(self.particle)
    end
    local parent = self:GetParent()
    self.particle = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_smolder_fix.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:SetParticleControlEnt(self.particle, 0, parent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(), false)
    ParticleManager:SetParticleControl(self.particle, 2, Vector(self.radius, self.radius, self.radius))
end

function modifier_ember_spirit_immolation_lua:IsAura()
    return true
end

function modifier_ember_spirit_immolation_lua:GetAuraDuration()
    return FrameTime()
end

function modifier_ember_spirit_immolation_lua:GetAuraRadius()
    local new_radius = self:GetAbility():GetSpecialValueFor("radius")
    if new_radius ~= self.radius then
        self.radius = new_radius
        if IsServer() then
            self:CreateParticle()
        end
    end
    return self.radius
end

function modifier_ember_spirit_immolation_lua:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_NONE 
end

function modifier_ember_spirit_immolation_lua:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY  
end

function modifier_ember_spirit_immolation_lua:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HEROES_AND_CREEPS  
end

function modifier_ember_spirit_immolation_lua:GetModifierAura()
    return "modifier_ember_spirit_immolation_lua_burn"
end

modifier_ember_spirit_immolation_lua_burn = modifier_ember_spirit_immolation_lua_burn or class({})
function modifier_ember_spirit_immolation_lua_burn:IsPurgable() return false end
function modifier_ember_spirit_immolation_lua_burn:IsPurgeException() return false end
function modifier_ember_spirit_immolation_lua_burn:RemoveOnDeath() return true end
function modifier_ember_spirit_immolation_lua_burn:IsHidden() return false end

function modifier_ember_spirit_immolation_lua_burn:OnCreated(data)
    if not IsServer() then return end
    local ability = self:GetAbility()
    self.damage = ability:GetSpecialValueFor("damage")
    self.tick_interval = ability:GetSpecialValueFor("tick_interval")
    self:StartIntervalThink(self.tick_interval)
end

function modifier_ember_spirit_immolation_lua_burn:OnRefresh(data)
    if not IsServer() then return end
    local ability = self:GetAbility()
    self.damage = self:GetSpecialValueFor("damage")
    self.tick_interval = self:GetSpecialValueFor("tick_interval")
end

function modifier_ember_spirit_immolation_lua_burn:OnIntervalThink()
    if not IsServer() then return end

    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = self.damage * self.tick_interval,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self:GetAbility(),
    })
end

function modifier_ember_spirit_immolation_lua_burn:GetStatusEffectName()
    return "particles/status_fx/status_effect_burn.vpcf"
end
