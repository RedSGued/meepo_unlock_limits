modifier_treant_living_armor_lua = modifier_treant_living_armor_lua or class({})
function modifier_treant_living_armor_lua:IsPurgable() return true end
function modifier_treant_living_armor_lua:IsPurgeException() return true end
function modifier_treant_living_armor_lua:RemoveOnDeath() return true end
function modifier_treant_living_armor_lua:IsHidden() return false end

function modifier_treant_living_armor_lua:OnCreated(data)
    if not IsServer() then return end
    self:GetParent():EmitSound("Hero_Treant.LivingArmor.Target")
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_treant/treant_livingarmor.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(particle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(particle, 1, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, nil, self:GetParent():GetAbsOrigin(), true)
    self:AddParticle(particle, false, false, -1, false, false)  
    self:StartIntervalThink(1)

    if self:GetParent().original_tower then
        self.original = self:GetParent().original_tower
    elseif self:GetParent().original_filler then
        self.original = self:GetParent().original_filler
    end 
end

function modifier_treant_living_armor_lua:OnIntervalThink()
    local heal_per_second = self:GetAbility():GetSpecialValueFor("heal_per_second")
    self:GetParent():HealWithParams(heal_per_second, self:GetAbility(), false, true, self:GetCaster(), false)
    SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, self:GetParent(), heal_per_second, nil)
end

function modifier_treant_living_armor_lua:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
    }
end

function modifier_treant_living_armor_lua:GetModifierPhysicalArmorBonus(event)
    return self:GetAbility():GetSpecialValueFor("bonus_armor")
end