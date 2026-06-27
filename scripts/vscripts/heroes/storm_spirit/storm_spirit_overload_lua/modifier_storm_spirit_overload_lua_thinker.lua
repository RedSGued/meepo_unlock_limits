LinkLuaModifier("modifier_storm_spirit_overload_lua_model_scale", "heroes/storm_spirit/storm_spirit_overload_lua/modifier_storm_spirit_overload_lua_model_scale", 0)

modifier_storm_spirit_overload_lua_thinker = modifier_storm_spirit_overload_lua_thinker or class({})

function modifier_storm_spirit_overload_lua_thinker:IsPurgable() return false end
function modifier_storm_spirit_overload_lua_thinker:IsPurgeException() return false end
function modifier_storm_spirit_overload_lua_thinker:RemoveOnDeath() return false end
function modifier_storm_spirit_overload_lua_thinker:IsHidden() return true end

function modifier_storm_spirit_overload_lua_thinker:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_storm_spirit_overload_lua_thinker:CustomOnAttackLanded(event)
    local attacker = event.attacker
    local parent = self:GetParent()
    if attacker == parent and self.overloaded then
        parent:AddNewModifier(parent, self:GetAbility(), "modifier_storm_spirit_overload_lua_model_scale", {stacks = 1})
        self.overloaded = false
    end
end

function modifier_storm_spirit_overload_lua_thinker:CustomOnAttack(event)
    local attacker = event.attacker
    local parent = self:GetParent()
    if attacker == parent then
        if attacker:HasModifier("modifier_storm_spirit_overload") or attacker:HasModifier("modifier_storm_spirit_electric_rave") then
            self.overloaded = true
        end
    end
end
