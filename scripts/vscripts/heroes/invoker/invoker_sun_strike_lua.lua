modifier_invoker_sun_strike_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_sun_strike_lua_cast_cd", "heroes/invoker/invoker_sun_strike_lua", LUA_MODIFIER_MOTION_NONE)

modifier_invoker_sun_strike_lua_cast_cd_cataclysm = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_sun_strike_lua_cast_cd_cataclysm", "heroes/invoker/invoker_sun_strike_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_invoker_sun_strike_lua_thinker", "heroes/invoker/invoker_sun_strike_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_sun_strike_lua()
    local kv = OrbController:GetAbilityKV("invoker_sun_strike_lua")
    if self:GetCursorTarget() == self:GetCaster() then
        kv.is_cataclysm = true
        local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_sun_strike_lua_cast_cd_cataclysm")
        if #custom_cd > 0 then
            kv.damage = 50
        end
        if kv.cataclysm_damage_pct > 0 then
            kv.damage = kv.damage * 0.75
        end
        kv.is_visible = true
        if self:GetCaster():HasScepter() and self:GetCaster():GetHeroFacetID() == 5 then
            local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
            for _,unit in pairs(units) do
                if unit:IsRealHero() then
                    for i=1,2 do
                        CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_sun_strike_lua_thinker", kv, unit:GetAbsOrigin() + RandomVector(RandomInt(90, 180)), self:GetCaster():GetTeamNumber(), false)
                        AddFOWViewer(self:GetCaster():GetTeamNumber(), self:GetCaster():GetCursorPosition(), kv.vision_distance, kv.vision_duration, true)
                    end
                end
            end
        end
    else
        local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_sun_strike_lua_cast_cd")
        if #custom_cd > 0 then
            kv.damage = 50
        end
        CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_sun_strike_lua_thinker", kv, self:GetCaster():GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
        AddFOWViewer(self:GetCaster():GetTeamNumber(), self:GetCaster():GetCursorPosition(), kv.vision_distance, kv.vision_duration, true)
    end
end

function invoker_invoke_lua:invoker_sun_strike_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_sun_strike_lua")
	local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_sun_strike_lua_cast_cd")
    if #custom_cd > 0 then
        kv.damage = 50
    end
    CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_sun_strike_lua_thinker", kv, self:GetCaster():GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
    AddFOWViewer(self:GetCaster():GetTeamNumber(), self:GetCaster():GetCursorPosition(), kv.vision_distance, kv.vision_duration, true)
end

modifier_invoker_sun_strike_lua_thinker = class({})

function modifier_invoker_sun_strike_lua_thinker:IsHidden()
	return true
end

function modifier_invoker_sun_strike_lua_thinker:IsPurgable()
	return false
end

function modifier_invoker_sun_strike_lua_thinker:OnCreated( kv )
    if not IsServer() then
        return
    end
	self.damage = kv.damage
	self.AbilityCooldown = kv.AbilityCooldown
	self.radius = kv.area_of_effect
	self.is_cataclysm = kv.is_cataclysm ~= nil
    self:SetDuration(kv.delay, false)
    if not kv.is_visible then
        local effect_cast = ParticleManager:CreateParticleForTeam( "particles/units/heroes/hero_invoker/invoker_sun_strike_team.vpcf", PATTACH_WORLDORIGIN, self:GetCaster(), self:GetCaster():GetTeamNumber() )
        ParticleManager:SetParticleControl( effect_cast, 0, self:GetParent():GetOrigin() )
        ParticleManager:SetParticleControl( effect_cast, 1, Vector( self.radius, 0, 0 ) )
        ParticleManager:ReleaseParticleIndex( effect_cast )
    else
        local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_invoker/invoker_sun_strike_team.vpcf", PATTACH_WORLDORIGIN, self:GetCaster() )
        ParticleManager:SetParticleControl( effect_cast, 0, self:GetParent():GetOrigin() )
        ParticleManager:SetParticleControl( effect_cast, 1, Vector( self.radius, 0, 0 ) )
        ParticleManager:ReleaseParticleIndex( effect_cast )
    end
    EmitSoundOnLocationForAllies( self:GetParent():GetOrigin(), "Hero_Invoker.SunStrike.Charge", self:GetCaster() )
end

function modifier_invoker_sun_strike_lua_thinker:OnDestroy( kv )
    if not IsServer() then
        return
    end
	local damageTable = {
		-- victim = target,
		attacker = self:GetCaster(),
		-- damage = self.damage,
		damage_type = DAMAGE_TYPE_PURE,
		ability = self:GetAbility()
	}
    local has_damage = false
	local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(),self:GetParent():GetOrigin(),nil,self.radius,DOTA_UNIT_TARGET_TEAM_ENEMY,DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,0,false)
    damageTable.damage = self.damage/#enemies
	for _,enemy in pairs(enemies) do
		damageTable.victim = enemy
		ApplyDamage(damageTable)
        has_damage = true
	end
	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_invoker/invoker_sun_strike.vpcf", PATTACH_WORLDORIGIN, self:GetCaster() )
	ParticleManager:SetParticleControl( effect_cast, 0, self:GetParent():GetOrigin() )
	ParticleManager:SetParticleControl( effect_cast, 1, Vector( self.radius, 0, 0 ) )
	ParticleManager:ReleaseParticleIndex( effect_cast )
	EmitSoundOnLocationWithCaster( self:GetParent():GetOrigin(), "Hero_Invoker.SunStrike.Ignite", self:GetCaster() )

    if has_damage and self:GetCaster():HasShard() and self:GetCaster():GetHeroFacetID() == 5 then
        if self.is_cataclysm and not self:GetCaster():HasModifier("modifier_invoker_sun_strike_lua_cast_cd_cataclysm") then
            self:GetAbility():invoker_forge_spirit_lua(self:GetParent():GetAbsOrigin())
        end
        if not self.is_cataclysm and not self:GetCaster():HasModifier("modifier_invoker_sun_strike_lua_cast_cd") then
            self:GetAbility():invoker_forge_spirit_lua(self:GetParent():GetAbsOrigin())
        end
    end
    local caster = self:GetCaster()
    local abi = self:GetAbility()
    Timers:CreateTimer(FrameTime(),function()
        if self.is_cataclysm then
            local mod = caster:FindModifierByName("modifier_invoker_sun_strike_lua_cast_cd_cataclysm")
            if not mod then
                caster:AddNewModifier(caster, abi, "modifier_invoker_sun_strike_lua_cast_cd_cataclysm", {duration = 60})
            else
                mod:SetDuration(60, true)
            end
        end
        if not self.is_cataclysm then
            local mod = caster:FindModifierByName("modifier_invoker_sun_strike_lua_cast_cd")
            if not mod then
                caster:AddNewModifier(caster, abi, "modifier_invoker_sun_strike_lua_cast_cd", {duration = self.AbilityCooldown})
            else
                mod:SetDuration(60, true)
            end
        end
    end)
	UTIL_Remove( self:GetParent() )
end
