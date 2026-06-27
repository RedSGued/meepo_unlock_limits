LinkLuaModifier("modifier_medusa_split_shot_lua", "heroes/medusa/medusa_split_shot_lua/modifier_medusa_split_shot_lua", 0)

medusa_split_shot_lua = medusa_split_shot_lua or class({})

function medusa_split_shot_lua:OnUpgrade()
    local veno_volley = self:GetCaster():FindAbilityByName("medusa_venomed_volley")
    if veno_volley then
        veno_volley:SetLevel(self:GetLevel())
    end
end

function medusa_split_shot_lua:OnToggle()
end

function medusa_split_shot_lua:GetIntrinsicModifierName()
    return "modifier_medusa_split_shot_lua"
end

function medusa_split_shot_lua:OnProjectileHit_ExtraData(hTarget, vLocation, data)
    if not hTarget then return end
    local process_procs = data.process_procs == 1
    local venomed = data.venomed == 1
    if venomed and process_procs then
        local ability = self:GetCaster():FindAbilityByName("medusa_venomed_volley")
        if ability then
            local duration = ability:GetSpecialValueFor("duration") * (1 - hTarget:GetStatusResistance())
            hTarget:AddNewModifier(self:GetCaster(), ability, "modifier_medusa_venomed_volley_slow", {duration = duration})
        end
    end
    self:GetCaster():PerformAttack(hTarget, false, process_procs, true, false, false, false, false)
end