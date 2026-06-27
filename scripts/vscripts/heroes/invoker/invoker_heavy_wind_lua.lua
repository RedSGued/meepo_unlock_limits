modifier_invoker_heavy_wind_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_heavy_wind_lua_cast_cd", "heroes/invoker/invoker_heavy_wind_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_invoker_heavy_wind_lua_slow", "heroes/invoker/invoker_heavy_wind_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_heavy_wind_lua()
    local kv = OrbController:GetAbilityKV("invoker_heavy_wind_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_heavy_wind_lua_cast_cd")
    if #custom_cd > 0 then
        kv.range = 100
    end
    local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(),self:GetCaster():GetOrigin(),nil,kv.radius,DOTA_UNIT_TARGET_TEAM_ENEMY,DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,0,false)
    for _,enemy in pairs(enemies) do
        if not enemy:IsDebuffImmune() then
            local func = function() 
                enemy:AddNewModifier(self:GetCaster(),self,"modifier_stunned",{duration = kv.stun_duration}) 
                enemy:AddNewModifier(self:GetCaster(),self,"modifier_invoker_heavy_wind_lua_slow",{duration = kv.slow_duration + kv.stun_duration, slow = kv.slow, damage = kv.damage}) 
            end
            local direction = (enemy:GetOrigin() - self:GetCaster():GetOrigin()):Normalized()
            local arc = enemy:AddNewModifier(self:GetCaster(),self,"modifier_generic_arc_lua",{
                dir_x = direction.x,
                dir_y = direction.y,
                speed = kv.range * 2,
                fix_end = false,
                duration = 0.5,
                height = 300
            })
            arc:SetEndCallback(func)
        else
            Timers:CreateTimer(0.5,function()
                enemy:AddNewModifier(self:GetCaster(),self,"modifier_stunned",{duration = kv.stun_duration}) 
                enemy:AddNewModifier(self:GetCaster(),self,"modifier_invoker_heavy_wind_lua_slow",{duration = kv.slow_duration + kv.stun_duration, slow = kv.slow, damage = kv.damage}) 
            end)
        end
    end
	local effect_cast = ParticleManager:CreateParticle( "particles/invoker_magicka/wind_knockback/wind_knockback.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
	ParticleManager:SetParticleControl( effect_cast, 1, Vector( 0, 0, 0 ) )
	ParticleManager:ReleaseParticleIndex( effect_cast )
	EmitSoundOn( "Hero_KeeperOfTheLight.BlindingLight", self:GetCaster() )
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_heavy_wind_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_heavy_wind_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_heavy_wind_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_heavy_wind_lua_cast_cd")
    if #custom_cd > 0 then
        kv.range = 100
    end
    local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(),self.remenant:GetOrigin(),nil,kv.radius,DOTA_UNIT_TARGET_TEAM_ENEMY,DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,0,false)
    for _,enemy in pairs(enemies) do
        if not enemy:IsDebuffImmune() then
            local func = function() 
                enemy:AddNewModifier(self:GetCaster(),self,"modifier_invoker_heavy_wind_lua_slow",{duration = kv.slow_duration, slow = kv.slow}) 
            end
            local direction = (enemy:GetOrigin() - self:GetCaster():GetOrigin()):Normalized()
            local arc = enemy:AddNewModifier(self:GetCaster(),self,"modifier_generic_arc_lua",{
                dir_x = direction.x,
                dir_y = direction.y,
                speed = kv.range,
                fix_end = false,
                duration = 1,
            })
            arc:SetEndCallback(func)
        else
            Timers:CreateTimer(kv.range / 200,function()
                enemy:AddNewModifier(self:GetCaster(),self,"modifier_invoker_heavy_wind_lua_slow",{duration = kv.slow_duration, slow = kv.slow}) 
            end)
        end
    end
	local effect_cast = ParticleManager:CreateParticle( "particles/invoker_magicka/wind_knockback/wind_knockback.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.remenant )
	ParticleManager:SetParticleControl( effect_cast, 1, Vector( 0, 0, 0 ) )
	ParticleManager:ReleaseParticleIndex( effect_cast )
	EmitSoundOn( "Hero_KeeperOfTheLight.BlindingLight", self.remenant )
end

modifier_invoker_heavy_wind_lua_slow = class({})
--Classifications template
function modifier_invoker_heavy_wind_lua_slow:GetTexture()
    return "invoker_heavy_wind_lua"
end

function modifier_invoker_heavy_wind_lua_slow:IsHidden()
    return false
end

function modifier_invoker_heavy_wind_lua_slow:IsDebuff()
    return true
end

function modifier_invoker_heavy_wind_lua_slow:IsPurgable()
    return true
end

function modifier_invoker_heavy_wind_lua_slow:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_heavy_wind_lua_slow:IsStunDebuff()
    return false
end

function modifier_invoker_heavy_wind_lua_slow:RemoveOnDeath()
    return true
end

function modifier_invoker_heavy_wind_lua_slow:DestroyOnExpire()
    return true
end

function modifier_invoker_heavy_wind_lua_slow:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.slow = kv.slow
    self.damage = kv.damage / 2
    self:SetHasCustomTransmitterData( true )
    self:ForceRefresh()
    self:StartIntervalThink(0.5)
end

function modifier_invoker_heavy_wind_lua_slow:OnIntervalThink()
    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = self.damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        damage_flags = 0,
        ability = self:GetAbility()
    })
end

function modifier_invoker_heavy_wind_lua_slow:AddCustomTransmitterData()
    return {
        slow = self.slow,
    }
end

function modifier_invoker_heavy_wind_lua_slow:HandleCustomTransmitterData( data )
    self.slow = data.slow
end

function modifier_invoker_heavy_wind_lua_slow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_invoker_heavy_wind_lua_slow:GetModifierMoveSpeedBonus_Percentage()
    return not self:GetParent():IsDebuffImmune() and -self.slow or 0
end