modifier_zuus_thundergods_wrath_lua_shield_waiter = modifier_zuus_thundergods_wrath_lua_shield_waiter or class({})

function modifier_zuus_thundergods_wrath_lua_shield_waiter:IsPurgable() return false end
function modifier_zuus_thundergods_wrath_lua_shield_waiter:IsPurgeException() return false end
function modifier_zuus_thundergods_wrath_lua_shield_waiter:RemoveOnDeath() return false end
function modifier_zuus_thundergods_wrath_lua_shield_waiter:IsHidden() return true end


function modifier_zuus_thundergods_wrath_lua_shield_waiter:OnCreated(data)
    if not IsServer() then return end
    local parent = self:GetParent()
    self.ability = parent:FindAbilityByName("zuus_thundergods_wrath")
end

function modifier_zuus_thundergods_wrath_lua_shield_waiter:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_TAKEDAMAGE 
    }
end

function modifier_zuus_thundergods_wrath_lua_shield_waiter:CustomOnTakeDamage(event)
    local attacker = event.attacker
    local ability = event.inflictor
    local parent = self:GetParent()
    local damage = event.damage
    if attacker == parent and ability and ability == self.ability then
        ability = self:GetAbility()
        local duration = ability:GetSpecialValueFor("shield_duration")
        attacker:AddNewModifier(attacker, ability, "modifier_zuus_thundergods_wrath_lua_shield", {damage=damage, duration = duration})
        attacker:AddNewModifier(attacker, ability, "modifier_zuus_thundergods_wrath_lua_shield_interface", {duration = duration})
    end
end