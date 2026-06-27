modifier_hobgen_attack_sound = class({})
function modifier_hobgen_attack_sound:IsHidden() return true end
function modifier_hobgen_attack_sound:IsPurgable() return false end
function modifier_hobgen_attack_sound:IsPurgeException() return false end
function modifier_hobgen_attack_sound:RemoveOnDeath() return false end

function modifier_hobgen_attack_sound:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_TRANSLATE_ATTACK_SOUND
    }
end

function modifier_hobgen_attack_sound:GetAttackSound()
    return "Hero_Lina.attack"
end

function modifier_hobgen_attack_sound:CustomOnAttackStart(data)
    if data.attacker == self:GetParent() then
        EmitSoundOn("Hero_Lina.PreAttack", self:GetParent())
    end
end