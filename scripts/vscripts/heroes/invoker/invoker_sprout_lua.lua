modifier_invoker_sprout_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_sprout_lua_cast_cd", "heroes/invoker/invoker_sprout_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier( "modifier_invoker_sprout_lua", "heroes/invoker/invoker_sprout_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_invoker_sprout_lua_slow", "heroes/invoker/invoker_sprout_lua", LUA_MODIFIER_MOTION_NONE )

function invoker_invoke_lua:invoker_sprout_lua()
    local kv = OrbController:GetAbilityKV("invoker_sprout_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_sprout_lua_cast_cd")
    if #custom_cd > 0 then
        kv.duration = 1
    end
    kv.duration = min(kv.duration, 15)
    vTargetPosition = self:GetCursorPosition()
    kv.trees_count = 8 + math.floor((kv.radius - 250) / 15)
    for i=1,kv.trees_count do 
        local pos = RotatePosition(Vector(0, 0, 0), QAngle(0, 360/kv.trees_count * i, 0), Vector(0, kv.radius, 0))
        local counter = kv.duration
        local tree = CreateTempTree( pos + vTargetPosition, kv.duration )
        -- Timers:CreateTimer(FrameTime(),function()
        --     counter = counter - FrameTime()
        --     if counter >= 0 then
        --         if tree:IsNull() then
        --             tree = CreateTempTree( pos + vTargetPosition, counter )
        --         end
        --         return FrameTime()
        --     end
        -- end)
        ResolveNPCPositions( pos + vTargetPosition, 64.0 )
    end
    local vision_counter = kv.duration
    Timers:CreateTimer(FrameTime(),function()
        vision_counter = vision_counter - FrameTime()
        local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), vTargetPosition, nil, kv.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_ALL, DOTA_UNIT_TARGET_FLAG_NONE, 0, false)
        for k,v in pairs(units) do
            v:AddNewModifier(self:GetCaster(), self, "modifier_mars_dauntless_effect", {duration = 0.1})
        end
        if vision_counter >= 0 then
            return FrameTime()
        end
    end)
    AddFOWViewer( self:GetCaster():GetTeamNumber(), vTargetPosition, kv.radius, kv.duration, false )
    EmitSoundOn( "Hero_Furion.Sprout", self:GetCaster() )
    local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_furion/furion_sprout_healing_aoe.vpcf", PATTACH_CUSTOMORIGIN, nil)
    ParticleManager:SetParticleControl(pcf, 0, vTargetPosition)
    ParticleManager:SetParticleControl(pcf, 1, Vector(kv.radius, kv.radius, kv.radius))
    Timers:CreateTimer(kv.duration,function()
        ParticleManager:DestroyParticle(pcf, true)
        ParticleManager:ReleaseParticleIndex(pcf)
    end)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_sprout_lua_cast_cd", {duration = kv.AbilityCooldown})
end

-- function invoker_invoke_lua:invoker_sprout_lua_remenant()
--     local kv = OrbController:GetAbilityKV("invoker_sprout_lua")
--     local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_sprout_lua_cast_cd")
--     if #custom_cd > 0 then
--         kv.duration = 1
--     end

--     vTargetPosition = self:GetCursorPosition()

--     for i=1,kv.trees_count do 
--         local pos = RotatePosition(Vector(0, 0, 0), QAngle(0, 360/kv.trees_count * i, 0), Vector(0, kv.radius, 0))
--         local counter = kv.duration
--         local tree = CreateTempTree( pos + vTargetPosition, kv.duration )
--         Timers:CreateTimer(FrameTime(),function()
--             counter = counter - FrameTime()
--             if counter >= 0 then
--                 if tree:IsNull() then
--                     tree = CreateTempTree( pos + vTargetPosition, counter )
--                 end
--                 return FrameTime()
--             end
--         end)
--         ResolveNPCPositions( pos + vTargetPosition, 64.0 )
--     end
-- end