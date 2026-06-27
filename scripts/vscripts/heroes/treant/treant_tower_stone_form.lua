LinkLuaModifier("modifier_treant_tower_stone_form_cast_animation", "heroes/treant/treant_tower_stone_form", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_treant_tower_stone_form", "heroes/treant/treant_tower_stone_form", LUA_MODIFIER_MOTION_NONE)

treant_tower_stone_form = class({})

function treant_tower_stone_form:OnSpellStart()
    if not IsServer() then return end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_treant_tower_stone_form_cast_animation", {duration = 1})
    self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_2)
end

modifier_treant_tower_stone_form_cast_animation = class({})
function modifier_treant_tower_stone_form_cast_animation:IsHidden() return true end
function modifier_treant_tower_stone_form_cast_animation:IsPurgable() return false end
function modifier_treant_tower_stone_form_cast_animation:IsPurgeException() return false end
function modifier_treant_tower_stone_form_cast_animation:RemoveOnDeath() return false end
function modifier_treant_tower_stone_form_cast_animation:CheckState()
    return
    {
        [MODIFIER_STATE_MAGIC_IMMUNE] = true,
        [MODIFIER_STATE_ATTACK_IMMUNE] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_STUNNED] = true,
    }
end

function modifier_treant_tower_stone_form_cast_animation:OnDestroy()
    if not IsServer() then return end
    self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_treant_tower_stone_form", {duration = self:GetAbility():GetSpecialValueFor("duration")})
end

modifier_treant_tower_stone_form = class({})
function modifier_treant_tower_stone_form:IsPurgable() return false end
function modifier_treant_tower_stone_form:IsPurgeException() return false end
function modifier_treant_tower_stone_form:RemoveOnDeath() return false end

function modifier_treant_tower_stone_form:CheckState()
    return
    {
        [MODIFIER_STATE_MAGIC_IMMUNE] = true,
        [MODIFIER_STATE_ATTACK_IMMUNE] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_STUNNED] = true,
    }
end

function modifier_treant_tower_stone_form:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
    }
end

function modifier_treant_tower_stone_form:GetOverrideAnimation()
    return ACT_DOTA_OVERRIDE_ABILITY_2
end

function modifier_treant_tower_stone_form:GetModifierConstantHealthRegen()
    return self:GetAbility():GetSpecialValueFor("hp_regen")
end