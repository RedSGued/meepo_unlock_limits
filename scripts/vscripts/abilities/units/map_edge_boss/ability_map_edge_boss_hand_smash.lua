LinkLuaModifier("modifier_ability_map_edge_boss_hand_smash_cast", "abilities/units/map_edge_boss/ability_map_edge_boss_hand_smash", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ability_map_edge_boss_hand_smash", "abilities/units/map_edge_boss/ability_map_edge_boss_hand_smash", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ability_map_edge_boss_hand_smash_stunned", "abilities/units/map_edge_boss/ability_map_edge_boss_hand_smash", LUA_MODIFIER_MOTION_NONE)

ability_map_edge_boss_hand_smash = class({})

function ability_map_edge_boss_hand_smash:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function ability_map_edge_boss_hand_smash:OnSpellStart()
    if not IsServer() then return end
    local modifier_ability_map_edge_boss_hand_smash_cast = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_ability_map_edge_boss_hand_smash_cast", {duration = 5})
    modifier_ability_map_edge_boss_hand_smash_cast.point = self:GetCursorPosition()
end

function ability_map_edge_boss_hand_smash:SpellStart(point)
    if not IsServer() then return end
    self:GetCaster():StartGestureFadeWithSequenceSettings(ACT_DOTA_CAST_ABILITY_4)
    local direction = (point - self:GetCaster():GetAbsOrigin())
    direction.z = 0
    local length = direction:Length2D()
    direction = direction:Normalized()
    if length > self:GetSpecialValueFor("range") then
        point = self:GetCaster():GetAbsOrigin() + direction * self:GetSpecialValueFor("range")
    end
    local modifier_ability_map_edge_boss_hand_smash = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_ability_map_edge_boss_hand_smash", {duration = 2})
    modifier_ability_map_edge_boss_hand_smash.point = point
end

modifier_ability_map_edge_boss_hand_smash_cast = class({})
function modifier_ability_map_edge_boss_hand_smash_cast:IsHidden() return true end
function modifier_ability_map_edge_boss_hand_smash_cast:IsPurgable() return false end
function modifier_ability_map_edge_boss_hand_smash_cast:IsPurgeException() return false end
function modifier_ability_map_edge_boss_hand_smash_cast:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.1)
end
function modifier_ability_map_edge_boss_hand_smash_cast:OnIntervalThink()
    if not IsServer() then return end
    self:GetCaster():FaceTowards(self.point)
    local forward = (self.point - self:GetCaster():GetAbsOrigin())
    forward.z = 0
    forward = forward:Normalized()
    local caster_forward = self:GetCaster():GetForwardVector()
    caster_forward.z = 0
    if caster_forward:Dot(forward) >= 0.9 then
        self:GetAbility():SpellStart(self.point)
        local parent = self:GetParent()
        self:Destroy()
    end
end

modifier_ability_map_edge_boss_hand_smash = class({})
function modifier_ability_map_edge_boss_hand_smash:IsHidden() return true end
function modifier_ability_map_edge_boss_hand_smash:IsPurgable() return false end
function modifier_ability_map_edge_boss_hand_smash:IsPurgeException() return false end
function modifier_ability_map_edge_boss_hand_smash:OnCreated()
    if not IsServer() then return end
    self:GetCaster():EmitSound("hand_hit")
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    self:StartIntervalThink(1.05)
end

function modifier_ability_map_edge_boss_hand_smash:OnIntervalThink()
    if not IsServer() then return end
    if self:GetCaster():HasModifier("modifier_fort_treant_hand_dead") then return end
    local particle = ParticleManager:CreateParticle("particles/ogre_hit_spin.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, self.point)
    ParticleManager:ReleaseParticleIndex(particle)
    local units = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), self.point, nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _,unit in pairs(units) do
        ApplyDamage({victim = unit, attacker = self:GetCaster(), damage = self:GetAbility():GetSpecialValueFor("damage"), damage_type = DAMAGE_TYPE_PURE, ability = self:GetAbility()})
        unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_ability_map_edge_boss_hand_smash_stunned", {duration = self:GetAbility():GetSpecialValueFor("stun_duration")})
    end

    local target = nil
    local modifier_treant_hand_grab_enemy_buff = self:GetCaster():FindModifierByName("modifier_treant_hand_grab_enemy_buff")
    if modifier_treant_hand_grab_enemy_buff then
        target = modifier_treant_hand_grab_enemy_buff.target
        if target ~= nil then
            ApplyDamage({victim = target, attacker = self:GetCaster(), damage = self:GetAbility():GetSpecialValueFor("damage") * 2, damage_type = DAMAGE_TYPE_PURE, ability = self:GetAbility()})
        end
    end

    --self:GetParent():EmitSound("Hero_EarthShaker.Totem")
end

function modifier_ability_map_edge_boss_hand_smash:CheckState()
    return
    {
        [MODIFIER_STATE_STUNNED] = true,
    }
end

function modifier_ability_map_edge_boss_hand_smash:OnDestroy()
    if not IsServer() then return end
    -- local original_forward = self:GetParent().original_forward
    -- local point = self:GetParent():GetAbsOrigin() + original_forward * 100
    -- self:GetParent():FaceTowards(point)
end

modifier_ability_map_edge_boss_hand_smash_stunned = class({})
function modifier_ability_map_edge_boss_hand_smash_stunned:IsPurgable() return false end
function modifier_ability_map_edge_boss_hand_smash_stunned:IsPurgeException() return false end

function modifier_ability_map_edge_boss_hand_smash_stunned:OnCreated()
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("particles/hand_attack_fx.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, Vector(self:GetDuration()+1, 0, 0))
    ParticleManager:ReleaseParticleIndex(particle)

    local point = self:GetParent():GetAbsOrigin() + Vector(0, 0, -100)
    self:GetParent():SetAbsOrigin(point)
end

function modifier_ability_map_edge_boss_hand_smash_stunned:CheckState()
    return
    {
        [MODIFIER_STATE_STUNNED] = true,
    }
end

function modifier_ability_map_edge_boss_hand_smash_stunned:OnDestroy()
    if not IsServer() then return end
    self:GetParent():StartGestureWithPlaybackRate(ACT_DOTA_SPAWN, 2)
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
end