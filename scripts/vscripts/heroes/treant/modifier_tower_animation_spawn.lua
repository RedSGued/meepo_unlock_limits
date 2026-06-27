modifier_tower_animation_spawn = class({})
function modifier_tower_animation_spawn:IsHidden() return true end
function modifier_tower_animation_spawn:IsPurgable() return false end
function modifier_tower_animation_spawn:IsPurgeException() return false end
function modifier_tower_animation_spawn:CheckState()
    return
    {
        [MODIFIER_STATE_STUNNED] = true,
    }
end