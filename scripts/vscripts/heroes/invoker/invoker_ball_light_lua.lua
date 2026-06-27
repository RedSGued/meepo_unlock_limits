modifier_invoker_ball_light_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_ball_light_lua_cast_cd", "heroes/invoker/invoker_ball_light_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_ball_light_lua()
    local kv = OrbController:GetAbilityKV("invoker_ball_light_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_ball_light_lua_cast_cd")
    if #custom_cd > 0 then
        kv.range = 400
    end
    local mod = self:GetCaster():AddNewModifier(self:GetCaster(),self,"modifier_invulnerable",{})
    self.speed = kv.speed
    self.range = kv.range
    local direction = (self:GetCursorPosition() - self:GetCaster():GetAbsOrigin()):Normalized()
    local range = math.min( (self:GetCursorPosition() - self:GetCaster():GetAbsOrigin()):Length2D(), kv.range )
    local arc = self:GetCaster():AddNewModifier(self:GetCaster(),self,"modifier_generic_arc_lua",{
        isStun = true,
        dir_x = direction.x,
        dir_y = direction.y,
        speed = kv.speed,
        fix_end = false,
        duration = range / kv.speed,
    })
    self:GetCaster():AddNoDraw()
    local effect_cast = ParticleManager:CreateParticle( "particles/invoker_magicka/invoker_remnant_dash/remnant_dash.vpcf", PATTACH_CUSTOMORIGIN, nil )
    ParticleManager:SetParticleControl( effect_cast, 0, self:GetCaster():GetAbsOrigin() )
    ParticleManager:SetParticleControl( effect_cast, 1, direction * kv.speed )
    mod:AddParticle(effect_cast,true,false,-1,false,false)

	EmitSoundOn( "Hero_EmberSpirit.FireRemnant.Cast", self:GetCaster() )
	EmitSoundOn( "Hero_EmberSpirit.FireRemnant.Activate", self:GetCaster() )

    arc:SetEndCallback(function() 
        mod:Destroy()
        -- StopSoundOn( "Hero_StormSpirit.BallLightning.Loop", self:GetCaster() )
        FindClearSpaceForUnit( self:GetCaster(), self:GetCaster():GetAbsOrigin(), false )
        self:GetCaster():RemoveNoDraw()
    end)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_ball_light_lua_cast_cd", {duration = kv.AbilityCooldown})
end

-- function invoker_invoke_lua:invoker_ball_light_lua_remenant()
--     local kv = OrbController:GetAbilityKV("invoker_ball_light_lua")
--     local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_ball_light_lua_cast_cd")
--     if #custom_cd > 0 then
--         kv.heal = 1
--     end
--     local mod = self:GetCaster():AddNewModifier(self:GetCaster(),self,"modifier_invulnerable",{})
--     self.speed = kv.speed
--     self.range = kv.range
--     local direction = (self:GetCursorPosition() - self:GetCaster():GetAbsOrigin()):Normalized()
--     local range = math.min( (self:GetCursorPosition() - self:GetCaster():GetAbsOrigin()):Length2D(), kv.range )
--     local arc = self:GetCaster():AddNewModifier(self:GetCaster(),self,"modifier_generic_arc_lua",{
--         isStun = true,
--         dir_x = direction.x,
--         dir_y = direction.y,
--         speed = kv.speed,
--         fix_end = false,
--         duration = range / kv.speed,
--     })

--     local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_stormspirit/stormspirit_ball_lightning.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
-- 	ParticleManager:SetParticleControlEnt( effect_cast,0,self:GetCaster(),PATTACH_POINT_FOLLOW,"attach_hitloc",self:GetCaster():GetOrigin(),true)
-- 	ParticleManager:SetParticleControlEnt( effect_cast,1,self:GetCaster(),PATTACH_POINT_FOLLOW,"attach_hitloc",self:GetCaster():GetOrigin(),true)
-- 	mod:AddParticle(effect_cast,false,false,-1,false,false)

-- 	EmitSoundOn( "Hero_StormSpirit.BallLightning", self:GetCaster() )
-- 	EmitSoundOn( "Hero_StormSpirit.BallLightning.Loop", self:GetCaster() )

--     arc:SetEndCallback(function() 
--         mod:Destroy()
--         StopSoundOn( "Hero_StormSpirit.BallLightning.Loop", self:GetCaster() )
--         FindClearSpaceForUnit( self:GetCaster(), self:GetCaster():GetAbsOrigin(), false )
--     end)
--     self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_ball_light_lua_cast_cd", {duration = kv.AbilityCooldown})
-- end