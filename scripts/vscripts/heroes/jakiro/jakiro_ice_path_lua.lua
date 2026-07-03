jakiro_ice_path_lua = class({})

LinkLuaModifier( "modifier_jakiro_ice_path_lua", "heroes/jakiro/jakiro_ice_path_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_jakiro_macropyre_30lvl", "heroes/jakiro/jakiro_ice_path_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_jakiro_liquid_fire_30lvl", "heroes/jakiro/jakiro_ice_path_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_jakiro_ice_path_lua_stun_cooldown", "heroes/jakiro/jakiro_ice_path_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_jakiro_ice_path_lua_thinker", "heroes/jakiro/jakiro_ice_path_lua.lua", LUA_MODIFIER_MOTION_NONE )

function jakiro_ice_path_lua:Spawn()
	if not IsServer() then return end
	Timers:CreateTimer(FrameTime(),function()
		self:GetCaster():AddAbility("jakiro_ice_path_detonate_lua")
	end)
end

function jakiro_ice_path_lua:OnAbilityUpgrade(hUpgradeAbility)
	if not self.jakiro_dual_breath_30lvl and hUpgradeAbility:GetAbilityName() == "jakiro_dual_breath" and hUpgradeAbility:bIsUpgraded() then
		self.jakiro_dual_breath_30lvl = true
		local abi = self:GetCaster():AddAbility("jakiro_dual_breath_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("jakiro_dual_breath", "jakiro_dual_breath_30lvl", false, true)
	end
	local abiName = hUpgradeAbility:GetAbilityName()
	if abiName == "jakiro_liquid_fire" or abiName == "jakiro_liquid_fire_30lvl" or abiName == "jakiro_liquid_ice" or abiName == "jakiro_liquid_ice_30lvl" then
		local caster = self:GetCaster()
		local isFire = abiName == "jakiro_liquid_fire" or abiName == "jakiro_liquid_fire_30lvl"
		local otherBase = isFire and "jakiro_liquid_ice" or "jakiro_liquid_fire"
		local other30 = isFire and "jakiro_liquid_ice_30lvl" or "jakiro_liquid_fire_30lvl"
		local thisFlag = isFire and "jakiro_liquid_fire_30lvl" or "jakiro_liquid_ice_30lvl"
		local otherFlag = isFire and "jakiro_liquid_ice_30lvl" or "jakiro_liquid_fire_30lvl"
		local lvl = hUpgradeAbility:GetLevel()
		local otherAbi = caster:FindAbilityByName(other30) or caster:FindAbilityByName(otherBase)
		if otherAbi and otherAbi:GetLevel() < lvl then
			otherAbi:SetLevel(lvl)
		end
		if hUpgradeAbility:bIsUpgraded() then
			if not self[thisFlag] then
				self[thisFlag] = true
				local baseName = isFire and "jakiro_liquid_fire" or "jakiro_liquid_ice"
				local this30 = isFire and "jakiro_liquid_fire_30lvl" or "jakiro_liquid_ice_30lvl"
				local abi = caster:AddAbility(this30)
				abi:SetLevel(lvl)
				abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
				caster:SwapAbilities(baseName, this30, false, true)
				caster:AddNewModifier_safe(caster, abi, "modifier_jakiro_liquid_fire_30lvl", {})
			end
			if not self[otherFlag] then
				local otherBaseAbi = caster:FindAbilityByName(otherBase)
				if otherBaseAbi then
					self[otherFlag] = true
					local otherAbi = caster:AddAbility(other30)
					otherAbi:SetLevel(otherBaseAbi:GetLevel())
					otherAbi:StartCooldown(otherBaseAbi:GetCooldownTimeRemaining())
					caster:SwapAbilities(otherBase, other30, false, true)
					caster:AddNewModifier_safe(caster, otherAbi, "modifier_jakiro_liquid_fire_30lvl", {})
				end
			end
		end
		return
	end
	if not self.jakiro_macropyre_30lvl and hUpgradeAbility:GetAbilityName() == "jakiro_macropyre" and hUpgradeAbility:bIsUpgraded() then
		self.jakiro_macropyre_30lvl = true
		local abi = self:GetCaster():AddAbility("jakiro_macropyre_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("jakiro_macropyre", "jakiro_macropyre_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_jakiro_macropyre_30lvl", {})
	end
end

function jakiro_ice_path_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "jakiro_ice_path_30lvl"
	end
	return "jakiro_ice_path"
end

function jakiro_ice_path_lua:OnSpellStart()
	if self:bIsUpgraded() then
		if self.thinker and not self.thinker:IsNull() then
			UTIL_Remove(self.thinker)
		end
	end
	local dir = self:GetCursorPosition() - self:GetCaster():GetOrigin()
	dir.z = 0
	dir = dir:Normalized()
	self.thinker = CreateModifierThinker(self:GetCaster(),self,"modifier_jakiro_ice_path_lua_thinker",{x = dir.x,y = dir.y,},self:GetCaster():GetOrigin(),self:GetCaster():GetTeamNumber(),false)
	if self:GetSpecialValueFor("detonate_damage") > 0 then
		self:GetCaster():SwapAbilities("jakiro_ice_path_lua", "jakiro_ice_path_detonate_lua", false, true)
	end
	for i=0,self:GetCaster():GetAbilityCount() do
		print(self:GetCaster():GetAbilityByIndex(i):GetAbilityName())
	end
end

modifier_jakiro_ice_path_lua_thinker = class({})

function modifier_jakiro_ice_path_lua_thinker:IsHidden()
	return false
end

function modifier_jakiro_ice_path_lua_thinker:IsDebuff()
	return false
end

function modifier_jakiro_ice_path_lua_thinker:IsStunDebuff()
	return false
end

function modifier_jakiro_ice_path_lua_thinker:IsPurgable()
	return false
end

function modifier_jakiro_ice_path_lua_thinker:DestroyOnExpire()
	return true
end

function modifier_jakiro_ice_path_lua_thinker:OnCreated( kv )
	self.parent = self:GetParent()
	self.caster = self:GetCaster()

	local damage = self:GetAbility():GetSpecialValueFor( "damage" )
	self.range = self:GetAbility():GetEffectiveCastRange( self.parent:GetAbsOrigin(), nil )
	self.delay = self:GetAbility():GetSpecialValueFor( "path_delay" )
	self.duration = self:GetAbility():GetSpecialValueFor( "path_duration" )
	self.radius = self:GetAbility():GetSpecialValueFor( "path_radius" )
	self.stun_duration = self:GetAbility():GetSpecialValueFor( "stun_duration" )

	self.detonate_damage = self:GetAbility():GetSpecialValueFor( "detonate_damage" )
	self.detonate_stun_duration = self:GetAbility():GetSpecialValueFor( "detonate_stun_duration" )
	self.detonate_projectile_speed = self:GetAbility():GetSpecialValueFor( "detonate_projectile_speed" )
	

	if not IsServer() then return end

	self.abilityDamageType = self:GetAbility():GetAbilityDamageType()
	self.abilityTargetTeam = self:GetAbility():GetAbilityTargetTeam()
	self.abilityTargetType = self:GetAbility():GetAbilityTargetType()
	self.abilityTargetFlags = self:GetAbility():GetAbilityTargetFlags()

	self.bIsUpdated = self:GetAbility():bIsUpgraded()
	self.delayed = true
	self.targets = {}
	local start_range = 12
	
	self.direction = Vector( kv.x, kv.y, 0 )
	self.startpoint = self.parent:GetOrigin() + self.direction + start_range
	self.endpoint = self.startpoint + self.direction * self.range
	
	if self.bIsUpdated then
		self.duration = 99999
		local effect_cast = ParticleManager:CreateParticle( "particles/jakiro_ice_path_30lvl.vpcf", PATTACH_WORLDORIGIN, self.parent )
		ParticleManager:SetParticleControl( effect_cast, 0, self.startpoint )
		ParticleManager:SetParticleControl( effect_cast, 1, self.endpoint )
		self:AddParticle(effect_cast, true, false, -1, false, false)

		local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_jakiro/jakiro_ice_path_b.vpcf", PATTACH_WORLDORIGIN, self.parent )
		ParticleManager:SetParticleControl( effect_cast, 0, self.startpoint )
		ParticleManager:SetParticleControl( effect_cast, 1, self.endpoint )
		ParticleManager:SetParticleControl( effect_cast, 2, Vector( self.delay + self.duration, 0, 0 ) )
		ParticleManager:SetParticleControl( effect_cast, 9, self.startpoint )
		ParticleManager:SetParticleControlEnt(effect_cast,9,self.caster,PATTACH_POINT_FOLLOW,"attach_attack1",Vector(0,0,0),true)
		self:AddParticle(effect_cast, true, false, -1, false, false)
	else
		local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_jakiro/jakiro_ice_path.vpcf", PATTACH_WORLDORIGIN, self.parent )
		ParticleManager:SetParticleControl( effect_cast, 0, self.startpoint )
		ParticleManager:SetParticleControl( effect_cast, 1, self.endpoint )
		ParticleManager:SetParticleControl( effect_cast, 2, Vector( self.delay, 0, 0 ) )
		ParticleManager:SetParticleControl( effect_cast, 3, Vector( self.radius, 0, 0 ) )
		ParticleManager:SetParticleControl( effect_cast, 6, Vector( self.detonate_damage == 0 and 1 or 0, 0, 0 ) )
		self:AddParticle(effect_cast, false, false, -1, false, false)

		local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_jakiro/jakiro_ice_path_b.vpcf", PATTACH_WORLDORIGIN, self.parent )
		ParticleManager:SetParticleControl( effect_cast, 0, self.startpoint )
		ParticleManager:SetParticleControl( effect_cast, 1, self.endpoint )
		ParticleManager:SetParticleControl( effect_cast, 2, Vector( self.delay + self.duration, 0, 0 ) )
		ParticleManager:SetParticleControl( effect_cast, 9, self.startpoint )
		ParticleManager:SetParticleControlEnt(effect_cast,9,self.caster,PATTACH_POINT_FOLLOW,"attach_attack1",Vector(0,0,0),true)
		self:AddParticle(effect_cast, false, false, -1, false, false)
	end
	self.damageTable = {
		-- victim = target,
		attacker = self.caster,
		damage = damage,
		damage_type = self.abilityDamageType,
		ability = self:GetAbility(), --Optional.
	}
	-- ApplyDamage(damageTable)

	self:StartIntervalThink( self.delay )

	EmitSoundOn( "Hero_Jakiro.IcePath.Cast", self.parent )


	EmitSoundOn( "Hero_Jakiro.IcePath", self.parent )
end

function modifier_jakiro_ice_path_lua_thinker:OnDestroy()
	if not IsServer() then return end
	local enemies = FindUnitsInLine(self.caster:GetTeamNumber(),self.startpoint,self.endpoint,nil,self.radius,self.abilityTargetTeam,self.abilityTargetType,self.abilityTargetFlags)

	if self.detonate_damage > 0 then
		self:GetCaster():SwapAbilities("jakiro_ice_path_lua", "jakiro_ice_path_detonate_lua", false, true)
		self:GetCaster():SwapAbilities("jakiro_ice_path_lua", "jakiro_ice_path_detonate_lua", true, false)
		if not self.bIsUpdated then
			for _,enemy in pairs(enemies) do
				-- if not self.targets[enemy] then
					self.targets[enemy] = true
					self.damageTable.victim = enemy
					self.damageTable.damage = self.detonate_damage
					ApplyDamage( self.damageTable )
					local duration = self.detonate_stun_duration
					duration = duration * (1 - enemy:GetStatusResistance())
					enemy:AddNewModifier(self.caster, self:GetAbility(),"modifier_jakiro_ice_path_lua",{ duration = duration })
				-- end
			end
		else
			for _,enemy in pairs(enemies) do
				-- if not enemy:HasModifier("modifier_jakiro_ice_path_lua") then
					self.damageTable.victim = enemy
					self.damageTable.damage = self.detonate_damage
					ApplyDamage( self.damageTable )
					local duration = self.detonate_stun_duration
					duration = duration * (1 - enemy:GetStatusResistance())
					enemy:AddNewModifier(self.caster, self:GetAbility(),"modifier_jakiro_ice_path_lua",{ duration = duration })
				-- end
			end
		end
	end
	UTIL_Remove( self:GetParent() )
end

function modifier_jakiro_ice_path_lua_thinker:OnIntervalThink()
	if self.delayed then
		self.delayed = false
		self:SetDuration( self.duration, false )
		self:StartIntervalThink( 0.03 )

		-- create vision along line
		local step = 0
		while step < self.range do
			local loc = self.startpoint + self.direction * step
			AddFOWViewer(
				self.caster:GetTeamNumber(),
				loc,
				self.radius,
				self.duration,
				false
			)

			step = step + self.radius
		end
		return
	end

	local enemies = FindUnitsInLine(self.caster:GetTeamNumber(),self.startpoint,self.endpoint,nil,self.radius,self.abilityTargetTeam,self.abilityTargetType,self.abilityTargetFlags)

	if not self.bIsUpdated then
		for _,enemy in pairs(enemies) do
			if not self.targets[enemy] then
				self.targets[enemy] = true
				self.damageTable.victim = enemy
				ApplyDamage( self.damageTable )
				local duration = min(self.stun_duration, self:GetRemainingTime())
				duration = duration * (1 - enemy:GetStatusResistance())
				enemy:AddNewModifier(self.caster, self:GetAbility(),"modifier_jakiro_ice_path_lua",{ duration = duration })
			end
		end
	else
		for _,enemy in pairs(enemies) do
			if not enemy:HasModifier("modifier_jakiro_ice_path_lua") and not enemy:HasModifier("modifier_jakiro_ice_path_lua_stun_cooldown") then
				self.damageTable.victim = enemy
				ApplyDamage( self.damageTable )
				local duration = min(self.stun_duration, self:GetRemainingTime())
				duration = duration * (1 - enemy:GetStatusResistance())
				enemy:AddNewModifier(self.caster, self:GetAbility(),"modifier_jakiro_ice_path_lua",{ duration = duration })
			end
		end
	end
end

modifier_jakiro_ice_path_lua = class({})

function modifier_jakiro_ice_path_lua:IsHidden()
	return false
end

function modifier_jakiro_ice_path_lua:IsDebuff()
	return true
end

function modifier_jakiro_ice_path_lua:IsStunDebuff()
	return true
end

function modifier_jakiro_ice_path_lua:IsPurgable()
	return true
end

function modifier_jakiro_ice_path_lua:IsPurgable()
	return true
end

function modifier_jakiro_ice_path_lua:OnCreated(data)
	if not IsServer() then return end
	EmitSoundOn("Hero_Jakiro.IcePath", self:GetParent())
end

function modifier_jakiro_ice_path_lua:OnDestroy()
	if not IsServer() then return end
	self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_jakiro_ice_path_lua_stun_cooldown", {duration = 1})
end

function modifier_jakiro_ice_path_lua:CheckState()
	return {
		[MODIFIER_STATE_STUNNED] = true,
		[MODIFIER_STATE_FROZEN] = true,
	}
end

function modifier_jakiro_ice_path_lua:GetEffectName()
	return "particles/units/heroes/hero_jakiro/jakiro_icepath_debuff.vpcf"
end

function modifier_jakiro_ice_path_lua:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

modifier_jakiro_ice_path_lua_stun_cooldown = class({})
function modifier_jakiro_ice_path_lua_stun_cooldown:IsHidden() return true end
function modifier_jakiro_ice_path_lua_stun_cooldown:IsDebuff() return false end
function modifier_jakiro_ice_path_lua_stun_cooldown:IsPurgable() return false end
function modifier_jakiro_ice_path_lua_stun_cooldown:IsPurgeException() return false end
function modifier_jakiro_ice_path_lua_stun_cooldown:IsStunDebuff() return false end
function modifier_jakiro_ice_path_lua_stun_cooldown:RemoveOnDeath() return true end
function modifier_jakiro_ice_path_lua_stun_cooldown:DestroyOnExpire() return true end

modifier_jakiro_macropyre_30lvl = class({})
function modifier_jakiro_macropyre_30lvl:IsHidden() return true end
function modifier_jakiro_macropyre_30lvl:IsDebuff() return false end
function modifier_jakiro_macropyre_30lvl:IsPurgable() return false end
function modifier_jakiro_macropyre_30lvl:IsPurgeException() return false end
function modifier_jakiro_macropyre_30lvl:IsStunDebuff() return false end
function modifier_jakiro_macropyre_30lvl:RemoveOnDeath() return false end
function modifier_jakiro_macropyre_30lvl:DestroyOnExpire() return false end

function modifier_jakiro_macropyre_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

function modifier_jakiro_macropyre_30lvl:CustomOnAttackLanded(data)
	if data.attacker == self:GetParent() then
		if self:GetParent():PassivesDisabled() then return end
		if data.target:IsBuilding() then return end
		data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_jakiro_macropyre_burn", {duration = 5})
	end
end

modifier_jakiro_liquid_fire_30lvl = class({})
function modifier_jakiro_liquid_fire_30lvl:IsHidden() return true end
function modifier_jakiro_liquid_fire_30lvl:IsDebuff() return false end
function modifier_jakiro_liquid_fire_30lvl:IsPurgable() return false end
function modifier_jakiro_liquid_fire_30lvl:IsPurgeException() return false end
function modifier_jakiro_liquid_fire_30lvl:IsStunDebuff() return false end
function modifier_jakiro_liquid_fire_30lvl:RemoveOnDeath() return false end
function modifier_jakiro_liquid_fire_30lvl:DestroyOnExpire() return false end

function modifier_jakiro_liquid_fire_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK
	}
end

function modifier_jakiro_liquid_fire_30lvl:CustomOnAttack(data)
	if data.attacker == self:GetParent() then
		if self:GetParent():PassivesDisabled() then return end
		if data.target:IsBuilding() then return end
		if data.target:GetTeamNumber() ~= self:GetParent():GetTeamNumber() and not data.no_attack_cooldown then	
			local enemies = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self:GetParent():Script_GetAttackRange() + 100, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_NOT_ATTACK_IMMUNE, FIND_ANY_ORDER, false)
			for _, enemy in pairs(enemies) do
				if enemy ~= data.target then
					self:GetParent():PerformAttack(enemy, false, true, true, true, true, false, false)
				end
			end
		end
	end
end

jakiro_ice_path_detonate_lua = class({})

function jakiro_ice_path_detonate_lua:Spawn()
	if not IsServer() then return end
	self:SetLevel(1)
end

function jakiro_ice_path_detonate_lua:OnSpellStart()
	local abi = self:GetCaster():FindAbilityByName("jakiro_ice_path_lua")
		self:GetCaster():SwapAbilities("jakiro_ice_path_lua", "jakiro_ice_path_detonate_lua", true, false)
		if abi and abi.thinker then
		abi.thinker:FindModifierByName("modifier_jakiro_ice_path_lua_thinker"):OnDestroy()
	end
end