LinkLuaModifier("modifier_item_shopkeeper_aegis", "items/item_shopkeeper_aegis", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_shopkeeper_aegis_debuff", "items/item_shopkeeper_aegis", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_shopkeeper_aegis_thinker", "items/item_shopkeeper_aegis", LUA_MODIFIER_MOTION_NONE)

item_shopkeeper_aegis = class({})

function item_shopkeeper_aegis:GetIntrinsicModifierName()
    return "modifier_item_shopkeeper_aegis"
end

function item_shopkeeper_aegis:OnSpellStart()
    if not IsServer() then return end
    local radius = self:GetSpecialValueFor("radius")
    local duration_debuff = self:GetSpecialValueFor("duration_debuff")
    local damage = self:GetSpecialValueFor("damage")
    local damage_for_time = self:GetSpecialValueFor("damage_for_time")
    local end_damage = damage + (GameRules:GetDOTATime(false, false) / 60) * damage_for_time
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, unit in pairs(units) do
        unit:AddNewModifier(self:GetCaster(), self, "modifier_item_shopkeeper_aegis_debuff", {duration = duration_debuff * (1 - unit:GetStatusResistance())})
        ApplyDamage({ attacker = self:GetCaster(), victim = unit, damage = end_damage, damage_type = DAMAGE_TYPE_MAGICAL, ability = self })
    end
    local particle = ParticleManager:CreateParticle("particles/shopkeeper_roar.vpcf", PATTACH_WORLDORIGIN, self:GetCaster())
    ParticleManager:SetParticleControl(particle, 0, self:GetCaster():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 27, Vector(0, 175, 255))
    ParticleManager:ReleaseParticleIndex(particle)
    self:GetCaster():EmitSound("Roshan.RevengeRoar")
end

modifier_item_shopkeeper_aegis = class({})
function modifier_item_shopkeeper_aegis:IsHidden() return true end
function modifier_item_shopkeeper_aegis:IsPurgable() return false end
function modifier_item_shopkeeper_aegis:IsPurgeException() return false end
function modifier_item_shopkeeper_aegis:RemoveOnDeath() return false end
function modifier_item_shopkeeper_aegis:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_REINCARNATION
    }
end
function modifier_item_shopkeeper_aegis:GetModifierConstantHealthRegen()
    return self:GetAbility():GetSpecialValueFor("health_regen")
end

function modifier_item_shopkeeper_aegis:ReincarnateTime()
    if IsServer() then
        self:GetCaster().respawn_aegis_percent = self:GetAbility():GetSpecialValueFor("health_mana_percent")
        self:GetCaster():StopAnimation()
        CreateModifierThinker( self:GetParent(), nil, "modifier_item_shopkeeper_aegis_thinker", { duration = 5 }, self:GetParent():GetAbsOrigin(), self:GetParent():GetTeamNumber(), false )
    end
    return 5
end

modifier_item_shopkeeper_aegis_debuff = class({})

function modifier_item_shopkeeper_aegis_debuff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
    }
end

function modifier_item_shopkeeper_aegis_debuff:CheckState()
    return
    {
        [MODIFIER_STATE_DISARMED] = true,
    }
end

function modifier_item_shopkeeper_aegis_debuff:GetModifierIncomingDamage_Percentage()
    return self:GetAbility():GetSpecialValueFor("incoming_damage")
end

function modifier_item_shopkeeper_aegis_debuff:GetEffectName()
    return "particles/shopkeeper_debuff_overhead_aegis.vpcf"
end

function modifier_item_shopkeeper_aegis_debuff:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end

modifier_item_shopkeeper_aegis_thinker = class({})
function modifier_item_shopkeeper_aegis_thinker:IsHidden() return true end
function modifier_item_shopkeeper_aegis_thinker:IsPurgable() return false end
function modifier_item_shopkeeper_aegis_thinker:IsPurgeException() return false end
function modifier_item_shopkeeper_aegis_thinker:RemoveOnDeath() return false end

function modifier_item_shopkeeper_aegis_thinker:OnCreated()
    if not IsServer() then return end
    self.reincarnate_time = 5
    local ReincarnateParticle = ParticleManager:CreateParticle( "particles/items_fx/aegis_timer.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
    ParticleManager:SetParticleControl(ReincarnateParticle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(ReincarnateParticle, 1, Vector(reincarnate_time,0,0))
    self:AddParticle(ReincarnateParticle, false, false, -1, false, false )
    self:GetParent():EmitSound("Aegis.Timer")
    if GameRules:IsDaytime() then
        self.vision_radius = 1800
    else 
        self.vision_radius = 800
    end
    AddFOWViewer(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), self.vision_radius, self.reincarnate_time, true)
end

function modifier_item_shopkeeper_aegis_thinker:OnDestroy()
    local particle = ParticleManager:CreateParticle("particles/items_fx/aegis_respawn_timer.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControl(particle, 1, Vector(0, 0, 0))  
    ParticleManager:SetParticleControl(particle, 3, self:GetCaster():GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(particle)
end