modifier_invoker_tornado_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_tornado_lua_cast_cd", "heroes/invoker/invoker_tornado_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_invoker_tornado_lua", "heroes/invoker/invoker_tornado_lua", LUA_MODIFIER_MOTION_BOTH)
LinkLuaModifier("modifier_invoker_tornado_lua_thinker", "heroes/invoker/invoker_tornado_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_tornado_lua()
    local kv = OrbController:GetAbilityKV("invoker_tornado_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_tornado_lua_cast_cd")
    if #custom_cd > 0 then
        kv.wex_damage = 20
        kv.lift_duration = 0
    end
    CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_tornado_lua_thinker", kv, self:GetCaster():GetAbsOrigin(), self:GetCaster():GetTeamNumber(), false)
    if self:GetCaster():FindAbilityByName("special_bonus_unique_invoker_3"):GetLevel() > 0 then
		kv.AbilityCooldown = kv.AbilityCooldown - 4
	end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_tornado_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_tornado_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_tornado_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_tornado_lua_cast_cd")
    if #custom_cd > 0 then
        kv.wex_damage = 20
        kv.lift_duration = 0
    end
    CreateModifierThinker(self.remenant, self, "modifier_invoker_tornado_lua_thinker", kv, self.remenant:GetAbsOrigin(), self:GetCaster():GetTeamNumber(), false)
    if self:GetCaster():FindAbilityByName("special_bonus_unique_invoker_3"):GetLevel() > 0 then
		kv.AbilityCooldown = kv.AbilityCooldown - 4
	end
end

modifier_invoker_tornado_lua_thinker = class({})
--Classifications template
function modifier_invoker_tornado_lua_thinker:IsHidden()
    return true
end

function modifier_invoker_tornado_lua_thinker:IsDebuff()
    return false
end

function modifier_invoker_tornado_lua_thinker:IsPurgable()
    return false
end

function modifier_invoker_tornado_lua_thinker:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_tornado_lua_thinker:IsStunDebuff()
    return false
end

function modifier_invoker_tornado_lua_thinker:RemoveOnDeath()
    return false
end

function modifier_invoker_tornado_lua_thinker:DestroyOnExpire()
    return true
end

function modifier_invoker_tornado_lua_thinker:OnCreated(kv)
    if not IsServer() then
        return
    end
    self.hitted = {}
    self.travel_distance = kv.travel_distance
    self.travel_speed = kv.travel_speed
    self.area_of_effect = kv.area_of_effect
    self.vision_distance = kv.vision_distance
    self.end_vision_duration = kv.end_vision_duration
    self.lift_duration = kv.lift_duration
    self.base_damage = kv.base_damage
    self.wex_damage = kv.wex_damage

    self.position_start = self:GetParent():GetAbsOrigin()
    self.twister_distance_interval = self:GetAbility():GetSpecialValueFor("twister_distance_interval")
    self.twister_counter = 1
    self.all_thinkers = {}

    EmitSoundOn("Hero_Invoker.Tornado", self:GetParent())
	self:GetParent():SetDayTimeVisionRange(self.vision_distance)
	self:GetParent():SetNightTimeVisionRange(self.vision_distance)

    self:SetDuration(self.travel_distance / self.travel_speed , false)
    self.move_frame = self.travel_speed * FrameTime()
    self.direction = (self:GetAbility():GetCaster():GetCursorPosition() - self:GetCaster():GetAbsOrigin()):Normalized()
    self:GetParent():SetAbsOrigin(self:GetParent():GetAbsOrigin() + self.direction * 125)

    self.pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_invoker/invoker_tornado.vpcf", PATTACH_WORLDORIGIN, self:GetParent())
    ParticleManager:SetParticleControl(self.pcf, 0, self:GetCaster():GetAbsOrigin())
    ParticleManager:SetParticleControl(self.pcf, 1, self.direction * self.travel_speed)
    self:AddParticle(self.pcf, false, false, -1, false, false)
    self:StartIntervalThink(FrameTime())
end

function modifier_invoker_tornado_lua_thinker:OnIntervalThink()
    if not IsServer() then
        return
    end
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.area_of_effect, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE, FIND_ANY_ORDER, false)
    for _, unit in pairs(units) do
        if not self.hitted[unit] then
            self.hitted[unit] = true
            local mod = unit:FindModifierByName("modifier_invoker_tornado_lua")
            if mod then
                mod.damage = mod.damage + self.wex_damage + self.base_damage
            else
                unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_tornado_lua", { duration = self.lift_duration, damage = self.wex_damage + self.base_damage })
            end
        end
    end
    if self:GetCaster():GetHeroFacetID() == 4 and self:GetCaster():HasScepter() and self.twister_distance_interval > 0 then
        if (self.position_start - self:GetParent():GetAbsOrigin()):Length2D() > (self.twister_distance_interval * self.twister_counter) then
            local pos = self.position_start + self.direction * self.twister_counter * self.twister_distance_interval
            table.insert(self.all_thinkers, CreateModifierThinker(self:GetCaster(), self:GetAbility(), "modifier_invoker_tornado_twister", {}, pos, self:GetCaster():GetTeamNumber(), false))
            self.twister_counter = self.twister_counter + 1
        end
    end
    self:GetParent():SetAbsOrigin(self:GetParent():GetAbsOrigin() + self.direction * self.move_frame)
end

function modifier_invoker_tornado_lua_thinker:OnDestroy()
    if not IsServer() then
        return
    end
    if self:GetCaster():GetHeroFacetID() == 4 and self:GetCaster():HasScepter() and self.twister_distance_interval > 0 then
        if (self.position_start - self:GetParent():GetAbsOrigin()):Length2D() > (self.twister_distance_interval * self.twister_counter) then
            local pos = self.position_start + self.direction * self.twister_counter * self.twister_distance_interval
            table.insert(self.all_thinkers, CreateModifierThinker(self:GetCaster(), self:GetAbility(), "modifier_invoker_tornado_twister", {}, pos, self:GetCaster():GetTeamNumber(), false))
            self.twister_counter = self.twister_counter + 1
        end
    end
    for _,thinker in pairs(self.all_thinkers) do
        thinker:FindModifierByName("modifier_invoker_tornado_twister"):SetDuration(4, true)
    end
    StopSoundOn("Hero_Invoker.Tornado", self:GetParent())
    AddFOWViewer(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), self.vision_distance, self.end_vision_duration, false)
    UTIL_Remove(self:GetParent())
end

modifier_invoker_tornado_lua = class({})
--Classifications template
function modifier_invoker_tornado_lua:GetTexture()
    return "invoker_tornado"
end

function modifier_invoker_tornado_lua:IsHidden()
    return false
end

function modifier_invoker_tornado_lua:IsDebuff()
    return true
end

function modifier_invoker_tornado_lua:IsPurgable()
    return false
end

function modifier_invoker_tornado_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_tornado_lua:IsStunDebuff()
    return false
end

function modifier_invoker_tornado_lua:RemoveOnDeath()
    return true
end

function modifier_invoker_tornado_lua:DestroyOnExpire()
    return true
end


function modifier_invoker_tornado_lua:OnCreated(kv)
	if not IsServer() then
        return
    end
    self.damage = kv.damage
	EmitSoundOn("Hero_Invoker.Tornado.Target", self:GetParent())
	self:GetParent():StartGesture(ACT_DOTA_FLAIL)
	self.angle = self:GetParent():GetAngles()
	self.abs = self:GetParent():GetAbsOrigin()
	self.cyc_pos = self:GetParent():GetAbsOrigin()
    
	self.pfx_name = "particles/units/heroes/hero_invoker/invoker_tornado_child.vpcf"
	self.pfx = ParticleManager:CreateParticle(self.pfx_name, PATTACH_CUSTOMORIGIN, self:GetParent())
	ParticleManager:SetParticleControlEnt(self.pfx, 0, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    self:AddParticle(self.pfx, false, false, -1, false, false)
	self:StartIntervalThink(FrameTime())
end

function modifier_invoker_tornado_lua:OnIntervalThink()
    if IsClient() then
        return
    end
	if not self:ApplyHorizontalMotionController() then
		self:Destroy()
		return
	end
	self:HorizontalMotion(self:GetParent(), FrameTime())
end

function modifier_invoker_tornado_lua:HorizontalMotion(unit, time)
	if not IsServer() then return end
	-- Change the Face Angle
	local angle = self:GetParent():GetAngles()
	local new_angle = RotateOrientation(angle, QAngle(0,20,0))
	self:GetParent():SetAngles(new_angle[1], new_angle[2], new_angle[3])
	-- Change the height at the first and last 0.3 sec
	if self:GetElapsedTime() <= 0.3 then
		self.cyc_pos.z = self.cyc_pos.z + 50
		self:GetParent():SetAbsOrigin(self.cyc_pos)
	elseif self:GetDuration() - self:GetElapsedTime() < 0.3 then
		self.step = self.step or (self.cyc_pos.z - self.abs.z) / ((self:GetDuration() - self:GetElapsedTime()) / FrameTime())
		self.cyc_pos.z = self.cyc_pos.z - self.step
		self:GetParent():SetAbsOrigin(self.cyc_pos)
	else -- Random move
		local pos = GetRandomPosition2D(self:GetParent():GetAbsOrigin(),5)
		while ((pos - self.abs):Length2D() > 50) do
			pos = GetRandomPosition2D(self:GetParent():GetAbsOrigin(),5)
		end
		self:GetParent():SetAbsOrigin(pos)
	end
end

function modifier_invoker_tornado_lua:OnDestroy()
	if not IsServer() then return end
	StopSoundOn("Hero_Invoker.Tornado.Target", self:GetParent())
	EmitSoundOn("Hero_Invoker.Tornado.LandDamage", self:GetParent())
    self:GetParent():Purge(false, true, false, false, false)
	self:GetParent():FadeGesture(ACT_DOTA_FLAIL)
	self:GetParent():SetAngles(self.angle[1], self.angle[2], self.angle[3])
	self:GetParent():SetAbsOrigin(self.abs)
	ResolveNPCPositions(self:GetParent():GetAbsOrigin(), 128)
    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = self.damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        damage_flags = 0,
        ability = self:GetAbility()
    })
end 

function modifier_invoker_tornado_lua:CheckState()
	return {
        [MODIFIER_STATE_STUNNED] = not self:GetParent():IsDebuffImmune(),
        [MODIFIER_STATE_INVULNERABLE] = not self:GetParent():IsDebuffImmune(),
        [MODIFIER_STATE_NO_HEALTH_BAR] = not self:GetParent():IsDebuffImmune(),
	}
end

function GetRandomPosition2D(vPosition, fRadius)
	local newPos = vPosition + Vector(1,0,0) * math.random(0-fRadius, fRadius)
	return RotatePosition(vPosition, QAngle(0,math.random(-360,360),0), newPos)
end