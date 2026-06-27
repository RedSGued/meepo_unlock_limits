LinkLuaModifier( "modifier_silencer_global_silence_lua", "heroes/silencer/silencer_global_silence_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_silencer_global_silence_aura_lua", "heroes/silencer/silencer_global_silence_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_silencer_curse_of_the_silent_lua", "heroes/silencer/silencer_curse_of_the_silent_lua/modifier_silencer_curse_of_the_silent_lua", 0)

silencer_global_silence_lua = class({})

function silencer_global_silence_lua:OnUpgrade()
	if self:bIsUpgraded() then
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_silencer_global_silence_aura_lua", {})
	end
end

function silencer_global_silence_lua:GetIntrinsicModifierName()
	if self:bIsUpgraded() then
		return "modifier_silencer_global_silence_aura_lua"
	end
end

function silencer_global_silence_lua:GetAbilityTextureName()
	return self:bIsUpgraded() and "silencer_global_silence_30lvl" or "silencer_global_silence"
end

function silencer_global_silence_lua:Precache(context)
	PrecacheResource("particle", "particles/units/heroes/hero_silencer/silencer_global_auraaoe.vpcf", context)
end

function silencer_global_silence_lua:GetCooldown(iLevel)
	local cooldown = self.BaseClass.GetCooldown(self, iLevel)
	if (cooldown * self:GetCaster():GetCooldownReduction()) < 20 then
		cooldown = 20 / self:GetCaster():GetCooldownReduction()
	end 
	return cooldown
end

function silencer_global_silence_lua:IsRefreshable()
	return false
end

function silencer_global_silence_lua:OnSpellStart()
	local caster = self:GetCaster()
	self:EndCooldown()
	self:SetActivated(false)
	local duration = self:GetDuration()
	if duration == 0 then
		duration = self:GetSpecialValueFor("first_duration")
	end
	local units = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
	for _, enemy in ipairs( units ) do
		enemy:AddNewModifier(caster, self, "modifier_silencer_global_silence_lua", {duration = duration * (1 - enemy:GetStatusResistance())})
		local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_silencer/silencer_global_silence_hero.vpcf", PATTACH_POINT_FOLLOW, enemy)
		ParticleManager:ReleaseParticleIndex(pcf)
	end
	duration = duration + self:GetSpecialValueFor("second_duration")
	Timers:CreateTimer(duration,function()
		self:SetActivated(true)
		self:UseResources(false, false, false, true)
	end)
	caster:EmitSound("Hero_Silencer.GlobalSilence.Effect")
	caster:EmitSound("Hero_Silencer.GlobalSilence.Cast")
	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_silencer/silencer_global_silence.vpcf", PATTACH_POINT_FOLLOW, caster)
	ParticleManager:ReleaseParticleIndex(pcf)
end

modifier_silencer_global_silence_lua = class({})
function modifier_silencer_global_silence_lua:IsHidden() return false end
function modifier_silencer_global_silence_lua:IsDebuff() return true end
function modifier_silencer_global_silence_lua:IsPurgable() return true end
function modifier_silencer_global_silence_lua:IsStunDebuff() return false end
function modifier_silencer_global_silence_lua:RemoveOnDeath() return true end
function modifier_silencer_global_silence_lua:DestroyOnExpire() return true end

function modifier_silencer_global_silence_lua:OnCreated(data)
	if not IsServer() then return end
	self.isProvidedByAura = data.isProvidedByAura == 1
	self:SetHasCustomTransmitterData( true )
	self.is_repeat = data.is_repeat == 1
	local caster = self:GetCaster()
	local curse = caster:FindAbilityByName("silencer_curse_of_the_silent_lua")
	local enemy = self:GetParent()
	local apply_curse = (caster:HasScepter() and curse and (curse:GetLevel() > 0)) or false
	local duration = curse:GetSpecialValueFor("duration")
	if apply_curse and enemy:IsRealHero() and not self.is_repeat then
		enemy:AddNewModifier(caster, curse, "modifier_silencer_curse_of_the_silent_lua", {duration = duration * (1 - enemy:GetStatusResistance())})
	end
end

function modifier_silencer_global_silence_lua:OnRefresh(data)
	if not IsServer() then return end

	self.is_repeat = data.is_repeat == 1
	local caster = self:GetCaster()
	local curse = caster:FindAbilityByName("silencer_curse_of_the_silent_lua")
	local enemy = self:GetParent()
	local apply_curse = (caster:HasScepter() and curse and (curse:GetLevel() > 0)) or false
	local duration = curse:GetSpecialValueFor("duration")
	if apply_curse and enemy:IsRealHero() and not self.is_repeat then
		enemy:AddNewModifier(caster, curse, "modifier_silencer_curse_of_the_silent_lua", {duration = duration * (1 - enemy:GetStatusResistance())})
	end

	self.isProvidedByAura = data.isProvidedByAura == 1
	self:SetHasCustomTransmitterData( true )
	local duration = self:GetAbility():GetDuration()
	if duration == 0 then
		duration = self:GetAbility():GetSpecialValueFor("first_duration")
	end
	self:StartIntervalThink(duration)
end

function modifier_silencer_global_silence_lua:OnIntervalThink(data)
	self:Destroy()
end

function modifier_silencer_global_silence_lua:AddCustomTransmitterData()
	return {
		isProvidedByAura = self.isProvidedByAura,
	}
end

function modifier_silencer_global_silence_lua:HandleCustomTransmitterData( data )
	self.isProvidedByAura = data.isProvidedByAura
end

function modifier_silencer_global_silence_lua:OnDestroy()
	if not IsServer() then return end
	if not self.is_repeat then return end 
	local duration = self:GetAbility():GetSpecialValueFor("second_duration")
	if duration and duration > 0 then
		self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_silencer_global_silence_lua", {duration = duration * (1 - self:GetParent():GetStatusResistance()), is_repeat=false})
	end
end

function modifier_silencer_global_silence_lua:CheckState()
	if self.isProvidedByAura and self:GetParent():IsDebuffImmune() then
		return
	end
	return {
		[MODIFIER_STATE_SILENCED] = true,
	}
end

function modifier_silencer_global_silence_lua:GetEffectName()
	return "particles/generic_gameplay/generic_silenced.vpcf"
end

function modifier_silencer_global_silence_lua:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

modifier_silencer_global_silence_aura_lua = modifier_silencer_global_silence_aura_lua or class({})
function modifier_silencer_global_silence_aura_lua:IsPurgable() return false end
function modifier_silencer_global_silence_aura_lua:IsPurgeException() return false end
function modifier_silencer_global_silence_aura_lua:RemoveOnDeath() return false end
function modifier_silencer_global_silence_aura_lua:IsHidden() return true end

function modifier_silencer_global_silence_aura_lua:OnCreated()
	if not IsServer() then return end
	self.aura_radius = self:GetAbility():GetSpecialValueFor("aura_radius")
	self.duration = self:GetAbility():GetDuration()
	if self.duration == 0 then
		self.duration = self:GetAbility():GetSpecialValueFor("first_duration")
	end
	self:CreateParticle()
	self:StartIntervalThink(FrameTime())
end

function modifier_silencer_global_silence_aura_lua:OnRefresh()
	if not IsServer() then return end
	self.aura_radius = self:GetAbility():GetSpecialValueFor("aura_radius")
	self.duration = self:GetAbility():GetDuration()
	if self.duration == 0 then
		self.duration = self:GetAbility():GetSpecialValueFor("first_duration")
	end
end

function modifier_silencer_global_silence_aura_lua:CreateParticle()
	if not self.particle then
		self.particle = ParticleManager:CreateParticle("particles/units/heroes/hero_silencer/silencer_global_auraaoe.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
		ParticleManager:SetParticleControl(self.particle, 1, Vector(self.aura_radius, 0, 0))
		self:AddParticle(self.particle, false, false, -1, false, false)
	end
end

function modifier_silencer_global_silence_aura_lua:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
	if parent:IsAlive() then
		local enemies = FindUnitsInRadius(parent:GetTeam(), parent:GetAbsOrigin(), nil, self.aura_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false)
		for _, enemy in pairs(enemies) do
			if not enemy:HasModifier("modifier_silencer_global_silence_lua") then
				enemy:AddNewModifier(parent, self:GetAbility(), "modifier_silencer_global_silence_lua", {duration=self.duration, isProvidedByAura=true})
			else
				enemy:FindModifierByName("modifier_silencer_global_silence_lua"):SetDuration(self.duration, true)
			end
		end
	end
    if not parent:IsAlive() then
        if self.particle then
            ParticleManager:DestroyParticle(self.particle, false)
            self.particle = nil
        end
        return
    end
    if parent:HasModifier("modifier_zuus_heavenly_jump_lua_sky") then return end
    if not self.particle then self:CreateParticle() end
end