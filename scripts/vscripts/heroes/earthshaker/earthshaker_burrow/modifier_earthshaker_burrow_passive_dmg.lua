modifier_earthshaker_burrow_passive_dmg = modifier_earthshaker_burrow_passive_dmg or class({})
function modifier_earthshaker_burrow_passive_dmg:IsPurgable() return false end
function modifier_earthshaker_burrow_passive_dmg:IsPurgeException() return false end
function modifier_earthshaker_burrow_passive_dmg:RemoveOnDeath() return true end
function modifier_earthshaker_burrow_passive_dmg:IsHidden() return false end
function modifier_earthshaker_burrow_passive_dmg:GetTexture() return "dragon_knight_breathe_fire" end 

function modifier_earthshaker_burrow_passive_dmg:OnCreated(data)
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_huskar/huskar_burning_spear_debuff.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    self:AddParticle(particle, false, false, -1, false, false)
    self.dmg = self:GetAbility():GetSpecialValueFor("lava_damage")
    self:StartIntervalThink(0.5)
    self:OnIntervalThink()
end

function modifier_earthshaker_burrow_passive_dmg:OnIntervalThink()
    ApplyDamage({
        attacker = self:GetCaster(),
        victim = self:GetParent(),
        damage = self.dmg * 0.5,
        damage_type = DAMAGE_TYPE_PURE
    })
end

function modifier_earthshaker_burrow_passive_dmg:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_earthshaker_burrow_passive_dmg:GetModifierMoveSpeedBonus_Percentage()
    return -self:GetAbility():GetSpecialValueFor("movement_slow")
end