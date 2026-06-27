modifier_invoker_purge_heal_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_purge_heal_lua_cast_cd", "heroes/invoker/invoker_purge_heal_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier( "modifier_invoker_purge_heal_lua", "heroes/invoker/invoker_purge_heal_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_invoker_purge_heal_lua_slow", "heroes/invoker/invoker_purge_heal_lua", LUA_MODIFIER_MOTION_NONE )

function invoker_invoke_lua:invoker_purge_heal_lua()
    local kv = OrbController:GetAbilityKV("invoker_purge_heal_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_purge_heal_lua_cast_cd")
    if #custom_cd > 0 then
        kv.heal = 1
        self:GetCaster():Purge(false, true, false, true, true)
    elseif #custom_cd == 1 then
        self:GetCaster():Purge(false, true, false, true, false)
    end
    self:GetCaster():HealWithParams(kv.heal, self:GetCaster(), false, false, self, false)
    SendOverheadEventMessage(self:GetCaster(), OVERHEAD_ALERT_HEAL, self:GetCaster(), kv.heal, self:GetCaster())
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_purge_heal_lua_cast_cd", {duration = kv.AbilityCooldown})
    local pcf = ParticleManager:CreateParticle("particles/invoker_magicka/dispell/dispell_shield.vpcf", PATTACH_CUSTOMORIGIN, self:GetCaster())
    ParticleManager:SetParticleControlEnt(pcf, 0, self:GetCaster(), PATTACH_ABSORIGIN, "attach_attack1", self:GetCaster():GetAbsOrigin(), false)
    -- ParticleManager:SetParticleControlEnt(pcf, 1, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetCaster():GetAbsOrigin(), false)
    -- ParticleManager:SetParticleControlEnt(pcf, 2, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetCaster():GetAbsOrigin(), false)
    Timers:CreateTimer(1,function()
        ParticleManager:DestroyParticle(pcf, false)
        ParticleManager:ReleaseParticleIndex(pcf)
    end)
    EmitSoundOn("Hero_Chen.HandOfGodHealHero", self:GetCaster())
end

function invoker_invoke_lua:invoker_purge_heal_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_purge_heal_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_purge_heal_lua_cast_cd")
    if #custom_cd > 0 then
        kv.heal = 1
    end
    self:GetCaster():Purge(false, true, false, true, true)
    self:GetCaster():HealWithParams(kv.heal, self:GetCaster(), false, false, self, false)
    SendOverheadEventMessage(self:GetCaster(), OVERHEAD_ALERT_HEAL, self:GetCaster(), kv.heal, self:GetCaster())
    -- local pcf = ParticleManager:CreateParticle("particles/invoker_magicka/dispell/dispell_shield.vpcf", PATTACH_CUSTOMORIGIN, self:GetCaster())
    -- ParticleManager:SetParticleControlEnt(pcf, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetCaster():GetAbsOrigin(), false)
    -- ParticleManager:SetParticleControlEnt(pcf, 1, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetCaster():GetAbsOrigin(), false)
    -- ParticleManager:SetParticleControlEnt(pcf, 2, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetCaster():GetAbsOrigin(), false)
    Timers:CreateTimer(1,function()
        ParticleManager:DestroyParticle(pcf, false)
        ParticleManager:ReleaseParticleIndex(pcf)
    end)
    EmitSoundOn("Hero_Chen.HandOfGodHealHero", self.remenant)
end