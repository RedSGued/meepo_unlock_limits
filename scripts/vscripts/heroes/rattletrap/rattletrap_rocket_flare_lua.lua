LinkLuaModifier( "modifier_rattletrap_rocket_flare_lua", "heroes/rattletrap/rattletrap_rocket_flare_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_rattletrap_battery_assault_30lvl", "heroes/rattletrap/rattletrap_rocket_flare_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_rattletrap_power_cogs_30lvl", "heroes/rattletrap/rattletrap_rocket_flare_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_bounty_hunter_shuriken_toss_lua_dummy", "heroes/bounty_hunter/bounty_hunter_shuriken_toss_lua", LUA_MODIFIER_MOTION_NONE )

rattletrap_rocket_flare_lua = class({})

function rattletrap_rocket_flare_lua:OnAbilityUpgrade(hUpgradeAbility)
	if not self.rattletrap_hookshot_30lvl and hUpgradeAbility:GetAbilityName() == "rattletrap_hookshot" and hUpgradeAbility:bIsUpgraded() then
		self.rattletrap_hookshot_30lvl = true
		local abi = self:GetCaster():AddAbility("rattletrap_hookshot_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("rattletrap_hookshot", "rattletrap_hookshot_30lvl", false, true)
	end
	if not self.rattletrap_battery_assault_30lvl and hUpgradeAbility:GetAbilityName() == "rattletrap_battery_assault" and hUpgradeAbility:bIsUpgraded() then
		self.rattletrap_battery_assault_30lvl = true
		local abi = self:GetCaster():AddAbility("rattletrap_battery_assault_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("rattletrap_battery_assault", "rattletrap_battery_assault_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_rattletrap_battery_assault_30lvl", {})
	end
	if not self.rattletrap_power_cogs_30lvl and hUpgradeAbility:GetAbilityName() == "rattletrap_power_cogs" and hUpgradeAbility:bIsUpgraded() then
		self.rattletrap_power_cogs_30lvl = true
		local abi = self:GetCaster():AddAbility("rattletrap_power_cogs_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("rattletrap_power_cogs", "rattletrap_power_cogs_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_rattletrap_power_cogs_30lvl", {})
	end
end

function rattletrap_rocket_flare_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "rattletrap_rocket_flare_30lvl"
    end
    return "rattletrap_rocket_flare"
end

function rattletrap_rocket_flare_lua:GetCooldown(iLevel)
	if self:GetCaster():HasModifier("modifier_rattletrap_overclocking") then
		return 3 / self:GetCaster():GetCooldownReduction()
	end
	return self.BaseClass.GetCooldown(self, iLevel)
end

function rattletrap_rocket_flare_lua:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

function rattletrap_rocket_flare_lua:OnSpellStart()
	local point = self:GetCursorPosition()
	local radius = self:GetSpecialValueFor("radius")
	self:SpawnRocket(point)
	if self:GetCaster():HasModifier("modifier_rattletrap_overclocking") then
		Timers:CreateTimer(0.2,function()
			local direction = (self:GetCaster():GetAbsOrigin() - self:GetCursorPosition()):Normalized()
			direction = RotatePosition(Vector(0,0,0), QAngle(0,90,0), direction)
			self:SpawnRocket(point + direction * (radius * 1.25))
			direction = RotatePosition(Vector(0,0,0), QAngle(0,180,0), direction)
			Timers:CreateTimer(0.1,function()
				self:SpawnRocket(point + direction * (radius * 1.25))
			end)
		end)
	end
end

function rattletrap_rocket_flare_lua:SpawnRocket(point)
	target = CreateUnitByName("npc_dota_companion", point, false, nil, nil, self:GetCaster():GetTeamNumber())
	target:AddNewModifier(self, nil, "modifier_bounty_hunter_shuriken_toss_lua_dummy", {})
	local projectile = {
		Target = target,
		Source = self:GetCaster(),
		Ability = self,
		EffectName = "particles/units/heroes/hero_rattletrap/rattletrap_rocket_flare.vpcf",
		bDodgable = false,
		bProvidesVision = true,
		iVisionRadius = self:GetSpecialValueFor("projectile_vision_radius"),
		iVisionTeamNumber = self:GetCaster():GetTeamNumber(),
		iMoveSpeed = 1800,
		bDrawsOnMinimap = true,
		iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1,
	}
	ProjectileManager:CreateTrackingProjectile(projectile)
	EmitSoundOn("Hero_Rattletrap.Rocket_Flare.Fire", self:GetCaster())
end

function rattletrap_rocket_flare_lua:OnProjectileHit(target, position)
	local caster = self:GetCaster()
	local radius = self:GetSpecialValueFor("radius")
	local slow_duration = self:GetSpecialValueFor("slow_duration")
	local duration = self:GetSpecialValueFor("duration")
	local damage = self:GetSpecialValueFor("damage")
	if self:bIsUpgraded() then
		damage = damage + self:GetCaster():GetAverageTrueAttackDamage(nil) * 0.3
	end
	local enemies = FindUnitsInRadius(caster:GetTeamNumber(), target:GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	EmitSoundOn("Hero_Rattletrap.Rocket_Flare.Explode", self:GetCaster())
	UTIL_Remove(target)
	for _, enemy in pairs(enemies) do
		ApplyDamage({victim = enemy, attacker = caster, damage = damage, damage_type = self:GetAbilityDamageType(), ability = self})
		enemy:AddNewModifier(self:GetCaster(), self, "modifier_rattletrap_rocket_flare_slow", {duration = slow_duration})
	end
	if self:GetSpecialValueFor("true_sight") >= 1 then
		CreateModifierThinker(self:GetCaster(), self, "modifier_custom_true_sight", {aura_radius = radius, duration = duration}, position, self:GetCaster():GetTeamNumber(), false)
	end
	AddFOWViewer( caster:GetTeamNumber(), position, radius, duration, false ) 
	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_rattletrap/rattletrap_rocket_flare_illumination.vpcf", PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(pcf, 0, position)
	ParticleManager:SetParticleControl(pcf, 1, Vector(duration,0,0))
	ParticleManager:ReleaseParticleIndex(pcf)
end

modifier_rattletrap_battery_assault_30lvl = class({})
--Classifications template
function modifier_rattletrap_battery_assault_30lvl:IsHidden()
	return true
end

function modifier_rattletrap_battery_assault_30lvl:IsDebuff()
	return false
end

function modifier_rattletrap_battery_assault_30lvl:IsPurgable()
	return false
end

function modifier_rattletrap_battery_assault_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_rattletrap_battery_assault_30lvl:IsStunDebuff()
	return false
end

function modifier_rattletrap_battery_assault_30lvl:RemoveOnDeath()
	return false
end

function modifier_rattletrap_battery_assault_30lvl:DestroyOnExpire()
	return false
end

function modifier_rattletrap_battery_assault_30lvl:OnCreated()
	if not IsServer() then
		return
	end
	self:StartIntervalThink(0.1)
end

function modifier_rattletrap_battery_assault_30lvl:OnIntervalThink()
	self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_rattletrap_battery_assault", {})
end

modifier_rattletrap_power_cogs_30lvl = class({})
--Classifications template
function modifier_rattletrap_power_cogs_30lvl:IsHidden()
	return true
end

function modifier_rattletrap_power_cogs_30lvl:IsDebuff()
	return false
end

function modifier_rattletrap_power_cogs_30lvl:IsPurgable()
	return false
end

function modifier_rattletrap_power_cogs_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_rattletrap_power_cogs_30lvl:IsStunDebuff()
	return false
end

function modifier_rattletrap_power_cogs_30lvl:RemoveOnDeath()
	return false
end

function modifier_rattletrap_power_cogs_30lvl:DestroyOnExpire()
	return false
end

function modifier_rattletrap_power_cogs_30lvl:OnCreated()
	if not IsServer() then
		return
	end
	self:SetStackCount(0)
	self:StartIntervalThink(FrameTime())
end

function modifier_rattletrap_power_cogs_30lvl:OnIntervalThink()
	if self:GetCaster():HasModifier("modifier_rattletrap_cog_self_bonuses") then
		print(self:GetCaster():FindModifierByName("modifier_rattletrap_cog_self_bonuses"):GetCaster():GetClassname())
		self:SetStackCount(1)
	elseif self:GetStackCount() == 1 then
		self:SetStackCount(0)
	end
end

-- function modifier_rattletrap_power_cogs_30lvl:CheckState()
-- 	if self:GetStackCount() == 1 then
-- 		return {
-- 			[MODIFIER_STATE_NO_HEALTH_BAR] = true,
-- 		}
-- 	end
-- end

function modifier_rattletrap_power_cogs_30lvl:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_MAGICAL,
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL,
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PURE
	}
end

function modifier_rattletrap_power_cogs_30lvl:CustomOnAbilityFullyCast(data)
    if data.ability:GetAbilityName() == "rattletrap_power_cogs_30lvl" then
        data.ability:EndCooldown()
        data.ability:SetActivated(false)
        Timers:CreateTimer(data.ability:GetSpecialValueFor("duration"),function()
			data.ability:SetActivated(true)
			data.ability:UseResources(false, false, false, true)
		end)
    end
end

function modifier_rattletrap_power_cogs_30lvl:GetAbsoluteNoDamagePhysical(event)
	local attacker = event.attacker
	if attacker and string.find(attacker:GetUnitName(), "dota_fountain") then
		return 0
	end
	return self:GetStackCount()
end

function modifier_rattletrap_power_cogs_30lvl:GetAbsoluteNoDamageMagical(event)
	local attacker = event.attacker
	if attacker and string.find(attacker:GetUnitName(), "dota_fountain") then
		return 0
	end
	return self:GetStackCount()
end

function modifier_rattletrap_power_cogs_30lvl:GetAbsoluteNoDamagePure(event)
	local attacker = event.attacker
	if attacker and string.find(attacker:GetUnitName(), "dota_fountain") then
		return 0
	end
	return self:GetStackCount()
end