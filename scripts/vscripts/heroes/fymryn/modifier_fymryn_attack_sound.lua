modifier_fymryn_attack_sound = class({})
function modifier_fymryn_attack_sound:IsHidden() return true end
function modifier_fymryn_attack_sound:IsPurgable() return false end
function modifier_fymryn_attack_sound:IsPurgeException() return false end
function modifier_fymryn_attack_sound:RemoveOnDeath() return false end

function modifier_fymryn_attack_sound:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_TRANSLATE_ATTACK_SOUND
    }
end

function modifier_fymryn_attack_sound:GetAttackSound()
    return "fymryn_attack"
end