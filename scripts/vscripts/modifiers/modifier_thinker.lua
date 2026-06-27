modifier_thinker = modifier_thinker or class({})
function modifier_thinker:IsPurgable() return false end
function modifier_thinker:IsPurgeException() return false end
function modifier_thinker:RemoveOnDeath() return false end
function modifier_thinker:IsHidden() return true end
function modifier_thinker:CheckState()
    return
    {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
    }
end
function modifier_thinker:CanParentBeAutoAttacked()
    return 0
end