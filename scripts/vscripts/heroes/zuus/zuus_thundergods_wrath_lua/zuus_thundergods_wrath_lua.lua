LinkLuaModifier("modifier_zuus_thundergods_wrath_lua_shield", "heroes/zuus/zuus_thundergods_wrath_lua/modifier_zuus_thundergods_wrath_lua_shield", 0)
LinkLuaModifier("modifier_zuus_thundergods_wrath_lua_shield_waiter", "heroes/zuus/zuus_thundergods_wrath_lua/modifier_zuus_thundergods_wrath_lua_shield_waiter", 0)
LinkLuaModifier("modifier_zuus_thundergods_wrath_lua_shield_interface", "heroes/zuus/zuus_thundergods_wrath_lua/modifier_zuus_thundergods_wrath_lua_shield_interface", 0)

zuus_thundergods_wrath_lua = zuus_thundergods_wrath_lua or class({})

-- function zuus_thundergods_wrath_lua:Spawn()
--     if not IsServer() then return end
--     local caster = self:GetCaster()
--     caster:AddNewModifier(caster, self, "modifier_zuus_thundergods_wrath_lua_shield_waiter", {})
-- end

function zuus_thundergods_wrath_lua:OnStolen(hSourceAbility)
    self.dismember = self:GetCaster():AddAbility("zuus_thundergods_wrath")
    self.dismember:SetHidden(true)
end

function zuus_thundergods_wrath_lua:OnUnStolen()
    if self.dismember then
        self:GetCaster():RemoveAbilityByHandle(self.dismember)
    end
end

function zuus_thundergods_wrath_lua:GetIntrinsicModifierName()
    return "modifier_zuus_thundergods_wrath_lua_shield_waiter"
end

function zuus_thundergods_wrath_lua:GetAbilityTextureName()
    return "zuus_thundergods_wrath_30lvl"
end

function zuus_thundergods_wrath_lua:OnSpellStart()
    local caster = self:GetCaster()
    local ability = caster:FindAbilityByName("zuus_thundergods_wrath")
    ability:OnSpellStart()
end

function zuus_thundergods_wrath_lua:OnUpgrade()
    local caster = self:GetCaster()
    local ability = caster:FindAbilityByName("zuus_thundergods_wrath")
    ability:SetLevel(self:GetLevel())
end