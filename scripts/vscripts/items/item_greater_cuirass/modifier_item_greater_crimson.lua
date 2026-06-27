modifier_item_greater_crimson = modifier_item_greater_crimson or class({})
function modifier_item_greater_crimson:IsPurgable() return true end
function modifier_item_greater_crimson:IsPurgeException() return true end
function modifier_item_greater_crimson:RemoveOnDeath() return true end
function modifier_item_greater_crimson:IsHidden() return false end

function modifier_item_greater_crimson:OnCreated(data)
    self.block_damage_active = self:GetAbility():GetSpecialValueFor("block_damage_active")
    self.block_chance_active = self:GetAbility():GetSpecialValueFor("block_chance_active")
    self.max_hp_pct = self:GetAbility():GetSpecialValueFor("max_hp_pct") / 100
    if not IsServer() then return end
    local particle_name = "particles/crimson_guard/crimson_guard.vpcf"
    if self:GetCaster() == self:GetParent() then
        particle_name = "particles/crimson_guard/crimson_guard_health_amplify.vpcf"
    end
    local particle = ParticleManager:CreateParticle(particle_name, PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(particle, 3, Vector(110, 1, 1))
    self:AddParticle(particle, false, false, 0, false, false)
    self:OnIntervalThink()
    self:StartIntervalThink(FrameTime())
end

function modifier_item_greater_crimson:OnIntervalThink()
    local stacks = 0
    local caster = self:GetCaster()
    stacks = stacks + caster:GetCountItemsInInventoryAndBackpack(nil, "item_greater_cuirass")
    self:SetStackCount(stacks)
end

function modifier_item_greater_crimson:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_PHYSICAL_CONSTANT_BLOCK,
        MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
        MODIFIER_PROPERTY_LIFESTEAL_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE 
    }
end

function modifier_item_greater_crimson:GetModifierPhysical_ConstantBlock(event)
    if IsServer() then 
        local particle = ParticleManager:CreateParticle("particles/crimson_guard/crimson_guard_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
        ParticleManager:SetParticleControl(particle, 3, Vector(110, 1, 1))
        ParticleManager:ReleaseParticleIndex(particle)
    end
    return ((self.block_damage_active) + self:GetCaster():GetMaxHealth() * self.max_hp_pct) * self:GetStackCount()
end

function modifier_item_greater_crimson:GetModifierHealAmplify_PercentageTarget()
    if  self:GetCaster() == self:GetParent() then
        return 100
    end
    return 0
end

function modifier_item_greater_crimson:GetModifierLifestealRegenAmplify_Percentage()
    if  self:GetCaster() == self:GetParent() then
        return 100
    end
    return 0
end

function modifier_item_greater_crimson:GetModifierHPRegenAmplify_Percentage()
    if  self:GetCaster() == self:GetParent() then
        return 100
    end
    return 0
end