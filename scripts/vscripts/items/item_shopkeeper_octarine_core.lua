LinkLuaModifier("modifier_item_shopkeeper_octarine_core", "items/item_shopkeeper_octarine_core", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_shopkeeper_octarine_core_buff", "items/item_shopkeeper_octarine_core", LUA_MODIFIER_MOTION_NONE)

item_shopkeeper_octarine_core = class({})

function item_shopkeeper_octarine_core:GetIntrinsicModifierName()
    return "modifier_item_shopkeeper_octarine_core"
end

function item_shopkeeper_octarine_core:OnSpellStart()
    if not IsServer() then return end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_item_shopkeeper_octarine_core_buff", {duration = self:GetSpecialValueFor("duration")})
end

modifier_item_shopkeeper_octarine_core = class({})
function modifier_item_shopkeeper_octarine_core:IsHidden() return true end
function modifier_item_shopkeeper_octarine_core:IsPurgable() return false end
function modifier_item_shopkeeper_octarine_core:IsPurgeException() return false end
function modifier_item_shopkeeper_octarine_core:RemoveOnDeath() return false end
function modifier_item_shopkeeper_octarine_core:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
    }
end
function modifier_item_shopkeeper_octarine_core:GetModifierHealthBonus()
    return self:GetAbility():GetSpecialValueFor("bonus_health")
end
function modifier_item_shopkeeper_octarine_core:GetModifierManaBonus()
    return self:GetAbility():GetSpecialValueFor("bonus_mana")
end
function modifier_item_shopkeeper_octarine_core:GetModifierConstantManaRegen()
    return self:GetAbility():GetSpecialValueFor("bonus_mana_regen")
end
function modifier_item_shopkeeper_octarine_core:GetModifierPercentageCooldown()
    return self:GetAbility():GetSpecialValueFor("bonus_cooldown")
end

modifier_item_shopkeeper_octarine_core_buff = class({})
function modifier_item_shopkeeper_octarine_core_buff:IsPurgable() return false end
function modifier_item_shopkeeper_octarine_core_buff:GetTexture() return "item_shopkeeper_octarine_core" end
function modifier_item_shopkeeper_octarine_core_buff:OnCreated()
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("amir4an/particles/shopkeeper/amir4anmods_shopkeeper_octarine_overhead.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    self:AddParticle(particle, false, false, -1, false, false)

    local particle = ParticleManager:CreateParticle("amir4an/particles/shopkeeper/amir4anmods_shopkeeper_octarine.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    self:AddParticle(particle, false, false, -1, false, false)

    self:GetCaster():EmitSound("ShopKeeper.Hero_sound_7")
end
function modifier_item_shopkeeper_octarine_core_buff:OnDestroy()
    if not IsServer() then return end
    self:GetCaster():StopSound("ShopKeeper.Hero_sound_7")
end
function modifier_item_shopkeeper_octarine_core_buff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
        MODIFIER_PROPERTY_MANACOST_PERCENTAGE_STACKING
    }
end
function modifier_item_shopkeeper_octarine_core_buff:GetModifierPercentageCooldown()
    return 75
end
function modifier_item_shopkeeper_octarine_core_buff:GetModifierPercentageManacostStacking()
    return -100
end
