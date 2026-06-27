modifier_invoker_pit_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_pit_lua_cast_cd", "heroes/invoker/invoker_pit_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_invoker_pit_lua_thinker", "heroes/invoker/invoker_pit_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_pit_lua_root", "heroes/invoker/invoker_pit_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_pit_lua_cooldown", "heroes/invoker/invoker_pit_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_pit_lua()
    local kv = OrbController:GetAbilityKV("invoker_pit_lua")
	local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_pit_lua_cast_cd")
    if #custom_cd > 0 then
        kv.root_duration = 0
        kv.damage = 5
    end
    CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_pit_lua_thinker", kv, self:GetCaster():GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_pit_lua_cast_cd", {duration = kv.AbilityCooldown})
end

function invoker_invoke_lua:invoker_pit_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_pit_lua")
	local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_pit_lua_cast_cd")
    if #custom_cd > 0 then
        kv.root_duration = 0
        kv.damage = 5
    end
    CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_pit_lua_thinker", kv, self:GetCaster():GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
end


modifier_invoker_pit_lua_thinker = class({})

function modifier_invoker_pit_lua_thinker:IsHidden()
	return false
end

function modifier_invoker_pit_lua_thinker:IsDebuff()
	return false
end

function modifier_invoker_pit_lua_thinker:IsPurgable()
	return false
end

function modifier_invoker_pit_lua_thinker:OnCreated( kv )
	if not IsServer() then return end
	self.root_duration = kv.root_duration
	self.root_interval = kv.root_interval
	self.radius = kv.radius
	self.duration = kv.duration
	self.damage = kv.damage

	self:StartIntervalThink( FrameTime() )
	self:OnIntervalThink()

	local effect_cast = ParticleManager:CreateParticle( "particles/invoker_magicka/invoker_root_aoe/root_aoe.vpcf", PATTACH_WORLDORIGIN, self:GetParent() )
	ParticleManager:SetParticleControl( effect_cast, 0, self:GetParent():GetOrigin() )
	ParticleManager:SetParticleControl( effect_cast, 1, Vector( self.radius, 1, 1 ) )
	ParticleManager:SetParticleControl( effect_cast, 2, Vector( self:GetDuration(), 0, 0 ) )

	self:AddParticle(effect_cast,false,false,-1,false,false)

	EmitSoundOn( "Hero_AbyssalUnderlord.PitOfMalice", self:GetParent() )
end

function modifier_invoker_pit_lua_thinker:OnDestroy()
	if not IsServer() then return end
	UTIL_Remove( self:GetParent() )
end

function modifier_invoker_pit_lua_thinker:OnIntervalThink()
	local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetOrigin(), nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)

	for _,enemy in pairs(enemies) do
		local modifier = enemy:FindModifierByNameAndCaster( "modifier_invoker_pit_lua_cooldown", self:GetCaster() )
		if not modifier then
            ApplyDamage({
                victim = enemy,
                attacker = self:GetCaster(),
                damage = self.damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                damage_flags = 0,
                ability = self:GetAbility()
            })
			if self.root_duration > 0 then
				enemy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_pit_lua_root", { duration = self.root_duration, damage = self.damage })
			end
			enemy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_pit_lua_cooldown", { duration = self.root_interval, damage = self.damage, x = self:GetParent():GetAbsOrigin().x, y = self:GetParent():GetAbsOrigin().y, radius = self.radius })
		end
	end
end

modifier_invoker_pit_lua_root = class({})

function modifier_invoker_pit_lua_root:IsHidden()
	return false
end

function modifier_invoker_pit_lua_root:IsDebuff()
	return true
end

function modifier_invoker_pit_lua_root:IsStunDebuff()
	return false
end

function modifier_invoker_pit_lua_root:IsPurgable()
	return true
end

function modifier_invoker_pit_lua_root:GetPriority()
	return MODIFIER_PRIORITY_HIGH
end

function modifier_invoker_pit_lua_root:OnCreated( kv )
	if not IsServer() then return end

	local hero = self:GetParent():IsHero()
	local sound_cast = "Hero_AbyssalUnderlord.Pit.TargetHero"
	if not hero then
		sound_cast = "Hero_AbyssalUnderlord.Pit.Target"
	end
	EmitSoundOn( sound_cast, self:GetParent() )
end

function modifier_invoker_pit_lua_root:CheckState()
	return {
		[MODIFIER_STATE_INVISIBLE] = false,
		[MODIFIER_STATE_ROOTED] = not self:GetParent():IsDebuffImmune(),
	}
end

function modifier_invoker_pit_lua_root:GetEffectName()
	return "particles/units/heroes/hero_ember_spirit/ember_spirit_searing_chains_debuff.vpcf"
end

function modifier_invoker_pit_lua_root:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

modifier_invoker_pit_lua_cooldown = class({})
--Classifications template
function modifier_invoker_pit_lua_cooldown:IsHidden()
    return true
end

function modifier_invoker_pit_lua_cooldown:IsDebuff()
    return false
end

function modifier_invoker_pit_lua_cooldown:IsPurgable()
    return false
end

function modifier_invoker_pit_lua_cooldown:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_pit_lua_cooldown:IsStunDebuff()
    return false
end

function modifier_invoker_pit_lua_cooldown:RemoveOnDeath()
    return true
end

function modifier_invoker_pit_lua_cooldown:DestroyOnExpire()
    return true
end

function modifier_invoker_pit_lua_cooldown:OnCreated(kv)
	if not IsServer() then
		return
	end
	self.center = Vector(kv.x, kv.y, 0)
	self.damage = kv.damage
	self.radius = kv.radius + 50
	self:StartIntervalThink(0.5)
	self:OnIntervalThink()
end

function modifier_invoker_pit_lua_cooldown:OnIntervalThink()
	if (self:GetParent():GetAbsOrigin() - self.center):Length2D() <= self.radius then
		ApplyDamage({
			victim = self:GetParent(),
			attacker = self:GetCaster(),
			damage = self.damage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			damage_flags = 0,
			ability = self:GetAbility()
		})
	end
end