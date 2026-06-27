LinkLuaModifier("modifier_dragon_knight_elder_dragon_form", "heroes/dragon_knight/dragon_knight_elder_dragon_form_lua.lua", LUA_MODIFIER_MOTION_NONE)

dragon_knight_elder_dragon_form_lua = class({})

function dragon_knight_elder_dragon_form_lua:GetAbilityTextureName()
    return "dragon_knight_elder_dragon_form"
end

function dragon_knight_elder_dragon_form_lua:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")
    
    caster:AddNewModifier(caster, self, "modifier_dragon_knight_elder_dragon_form", {duration = duration})
    caster:EmitSound("Hero_DragonKnight.ElderDragonForm")
end

modifier_dragon_knight_elder_dragon_form = class({})

function modifier_dragon_knight_elder_dragon_form:IsHidden() return false end
function modifier_dragon_knight_elder_dragon_form:IsDebuff() return false end
function modifier_dragon_knight_elder_dragon_form:IsPurgable() return false end
function modifier_dragon_knight_elder_dragon_form:RemoveOnDeath() return true end
function modifier_dragon_knight_elder_dragon_form:DestroyOnExpire() return true end

function modifier_dragon_knight_elder_dragon_form:OnCreated()
    if not IsServer() return end
    
    local ability = self:GetAbility()
    self.bonus_movement_speed = ability:GetSpecialValueFor("bonus_movement_speed")
    self.bonus_attack_range = ability:GetSpecialValueFor("bonus_attack_range")
    self.bonus_attack_damage = ability:GetSpecialValueFor("bonus_attack_damage")
    self.model_scale = ability:GetSpecialValueFor("model_scale")
    
    local caster = self:GetCaster()
    caster:AddNewModifier(caster, nil, "modifier_dragon_knight_elder_dragon_form_transform", {duration = self:GetDuration()})
end

function modifier_dragon_knight_elder_dragon_form:OnDestroy()
    if not IsServer() return end
    local caster = self:GetCaster()
    if caster:HasModifier("modifier_dragon_knight_elder_dragon_form_transform") then
        caster:RemoveModifierByName("modifier_dragon_knight_elder_dragon_form_transform")
    end
end

function modifier_dragon_knight_elder_dragon_form:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_MODEL_SCALE,
    }
end

function modifier_dragon_knight_elder_dragon_form:GetModifierMoveSpeedBonus_Percentage()
    return self.bonus_movement_speed
end

function modifier_dragon_knight_elder_dragon_form:GetModifierAttackRangeBonus()
    return self.bonus_attack_range
end

function modifier_dragon_knight_elder_dragon_form:GetModifierPreAttack_BonusDamage()
    return self.bonus_attack_damage
end

function modifier_dragon_knight_elder_dragon_form:GetModifierModelScale()
    return self.model_scale
end

modifier_dragon_knight_elder_dragon_form_transform = class({})

function modifier_dragon_knight_elder_dragon_form_transform:IsHidden() return true end
function modifier_dragon_knight_elder_dragon_form_transform:IsDebuff() return false end
function modifier_dragon_knight_elder_dragon_form_transform:IsPurgable() return false end
function modifier_dragon_knight_elder_dragon_form_transform:RemoveOnDeath() return true end
function modifier_dragon_knight_elder_dragon_form_transform:DestroyOnExpire() return true end

function modifier_dragon_knight_elder_dragon_form_transform:OnCreated()
    if not IsServer() return end
    local caster = self:GetParent()
    
    local model = "models/heroes/dragon_knight/dragon_knight.vmdl"
    caster:SetModel(model)
    caster:SetOriginalModel(model)
end
