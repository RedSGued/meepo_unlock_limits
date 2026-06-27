LinkLuaModifier( "modifier_arc_warden_spark_wraith_lua", "heroes/arc_warden/arc_warden_spark_wraith_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_arc_warden_spark_wraith_lua_slow", "heroes/arc_warden/arc_warden_spark_wraith_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_arc_warden_spark_passive_death_waiter", "heroes/arc_warden/modifier_arc_warden_spark_passive_death_waiter", 0)

arc_warden_spark_wraith_lua = class({})

function arc_warden_spark_wraith_lua:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

function arc_warden_spark_wraith_lua:Precache(context)
    PrecacheResource("particle", "particles/spark_passive/spark_passive.vpcf", context)
end

function arc_warden_spark_wraith_lua:GetIntrinsicModifierName()
    return "modifier_arc_warden_spark_passive_death_waiter"
end

function arc_warden_spark_wraith_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "arc_warden_spark_wraith_30lvl"
	end
	return "arc_warden_spark_wraith"
end

function arc_warden_spark_wraith_lua:OnUpgrade()
	if self:bIsUpgraded() then
		local abi = self:GetCaster():FindAbilityByName("arc_warden_spark_passive")
		if abi then
			abi:SetLevel(1)
		end
	end
end

function arc_warden_spark_wraith_lua:OnSpellStart()
	CreateModifierThinker(self:GetCaster(), self, "modifier_arc_warden_spark_wraith_lua", {duration = self:GetSpecialValueFor("duration")}, self:GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
end

function arc_warden_spark_wraith_lua:OnProjectileHit_ExtraData(target, vLocation, ExtraData)
	local caster = self:GetCaster()

	if target then
		EmitSoundOn("Hero_ArcWarden.SparkWraith.Damage", target)
		EmitSoundOn("Hero_ArcWarden.SparkWraith.Appear", target)

		local ministun_duration
		local damage
		-- if self:GetSpecialValueFor("facet_picture") == 0 then
			damage = self:GetSpecialValueFor("spark_damage_base")
			ministun_duration = self:GetSpecialValueFor("ministun_duration")
		-- else
		-- 	damage = self:GetSpecialValueFor("spark_damage_base")
		-- 	ministun_duration = self:GetSpecialValueFor("ministun_duration")
		-- end
		if ExtraData.second_sparc then
			damage = self:GetSpecialValueFor("spark_damage_base") * self:GetSpecialValueFor("second_wraith_damage_pct") / 100
		end
		target:AddNewModifier(caster, self, "modifier_arc_warden_spark_wraith_lua_slow", {duration = ministun_duration * (1 - target:GetStatusResistance())})
		-- if target:IsCreep() then
		-- 	damage = damage * (self:GetSpecialValueFor("creep_damage_bonus_pct")/ 100 + 1)
		-- end
		ApplyDamage({
			victim = target,
			attacker = caster,
			damage = damage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			damage_flags = DOTA_DAMAGE_FLAG_NONE,
			ability = self
		})
		AddFOWViewer(caster:GetTeamNumber(), vLocation, self:GetSpecialValueFor("wraith_vision_radius"), self:GetSpecialValueFor("wraith_vision_duration"), true)
		if ExtraData.second_sparc then
			return
		end
		-- if self:GetCaster():HasScepter() then
		-- 	CreateModifierThinker(self:GetCaster(), self, "modifier_arc_warden_spark_wraith_lua", {duration = self:GetSpecialValueFor("duration"), second_sparc = true}, target:GetAbsOrigin(), self:GetCaster():GetTeamNumber(), false)
		-- end
	end
end

modifier_arc_warden_spark_wraith_lua = class({})
function modifier_arc_warden_spark_wraith_lua:IsHidden() return true end
function modifier_arc_warden_spark_wraith_lua:IsDebuff() return false end
function modifier_arc_warden_spark_wraith_lua:IsPurgable() return false end
function modifier_arc_warden_spark_wraith_lua:IsPurgeException() return false end
function modifier_arc_warden_spark_wraith_lua:IsStunDebuff() return false end
function modifier_arc_warden_spark_wraith_lua:RemoveOnDeath() return true end
function modifier_arc_warden_spark_wraith_lua:DestroyOnExpire() return true end

function modifier_arc_warden_spark_wraith_lua:OnCreated(data)
	if not IsServer() then return end
	self.active = false
	self.radius = self:GetAbility():GetSpecialValueFor("radius")
	-- if self:GetAbility():GetSpecialValueFor("facet_picture") == 0 then
		self.base_activation_delay = self:GetAbility():GetSpecialValueFor("base_activation_delay")
		self.wraith_speed_base = self:GetAbility():GetSpecialValueFor("wraith_speed_base")
		self.ministun_duration = self:GetAbility():GetSpecialValueFor("ministun_duration")
	-- else
	-- 	self.base_activation_delay = self:GetAbility():GetSpecialValueFor("tempest_activation_delay")
	-- 	self.wraith_speed_base = self:GetAbility():GetSpecialValueFor("wraith_speed_tempest")
	-- 	self.ministun_duration = self:GetAbility():GetSpecialValueFor("ministun_duration_tempest")
	-- end
	-- if data.second_sparc then
	-- 	self.second_sparc = true
	-- 	self.radius = self:GetAbility():GetSpecialValueFor("scepter_radius")
	-- 	self.base_activation_delay = self:GetAbility():GetSpecialValueFor("scepter_activation_delay")
	-- end
	self.wraith_vision_radius = self:GetAbility():GetSpecialValueFor("radius")

	self.fow = AddFOWViewer(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), self.radius, self:GetDuration(), true)
	-- if self:GetAbility():GetSpecialValueFor("facet_picture") == 0 then
		local startup_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_arc_warden/arc_warden_wraith.vpcf", PATTACH_WORLDORIGIN, thinker)
		ParticleManager:SetParticleControl(startup_particle, 0, self:GetParent():GetAbsOrigin())
		ParticleManager:SetParticleControl(startup_particle, 1, Vector(self.radius, self.radius, self.radius))
		self:AddParticle(startup_particle, false, false, 1, false, false)
	-- else
	-- 	local startup_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_arc_warden/arc_warden_wraith_tempest.vpcf", PATTACH_WORLDORIGIN, thinker)
	-- 	ParticleManager:SetParticleControl(startup_particle, 0, self:GetParent():GetAbsOrigin())
	-- 	ParticleManager:SetParticleControl(startup_particle, 1, Vector(self.radius, self.radius, self.radius))
	-- 	self:AddParticle(startup_particle, false, false, 1, false, false)
	-- end
	local startup_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_arc_warden/arc_warden_wraith_cast.vpcf", PATTACH_WORLDORIGIN, thinker)
	ParticleManager:SetParticleControl(startup_particle, 1, self:GetParent():GetAbsOrigin())
    self:AddParticle(startup_particle, false, false, 1, false, false)
	EmitSoundOn("Hero_ArcWarden.SparkWraith.Loop", self:GetParent())
	EmitSoundOn("Hero_ArcWarden.SparkWraith.Cast", self:GetCaster())
	
	self:StartIntervalThink(self.base_activation_delay)
end

function modifier_arc_warden_spark_wraith_lua:OnIntervalThink()
	if not self.active then
		self.active = true
		self:StartIntervalThink(FrameTime())
	end
	local units = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST, false)
	if units[1] then
		EmitSoundOn("Hero_ArcWarden.SparkWraith.Activate", self:GetParent())
		ProjectileManager:CreateTrackingProjectile({
			Target = units[1],
			Source = thinker,
			Ability = self:GetAbility(),	
			EffectName = "particles/units/heroes/hero_arc_warden/arc_warden_wraith_prj.vpcf",
			vSourceLoc = self:GetParent():GetAbsOrigin(),
			bDrawsOnMinimap = false,
			iSourceAttachment = 1,
			iMoveSpeed = self.wraith_speed_base,
			bDodgeable = false,
			bProvidesVision = true,
			iVisionRadius = self.wraith_vision_radius,
			iVisionTeamNumber = self:GetCaster():GetTeam(),
			bVisibleToEnemies = true,
			flExpireTime = nil,
			bReplaceExisting = false,
			ExtraData = {second_sparc = self.second_sparc}
		})
		if units[2] then
			ProjectileManager:CreateTrackingProjectile({
				Target = units[2],
				Source = thinker,
				Ability = self:GetAbility(),	
				EffectName = "particles/units/heroes/hero_arc_warden/arc_warden_wraith_prj.vpcf",
				vSourceLoc = self:GetParent():GetAbsOrigin(),
				bDrawsOnMinimap = false,
				iSourceAttachment = 1,
				iMoveSpeed = self.wraith_speed_base,
				bDodgeable = false,
				bProvidesVision = true,
				iVisionRadius = self.wraith_vision_radius,
				iVisionTeamNumber = self:GetCaster():GetTeam(),
				bVisibleToEnemies = true,
				flExpireTime = nil,
				bReplaceExisting = false,
				ExtraData = {second_sparc = true}
			})
		end
		self:StartIntervalThink(-1)
		self:Destroy()
	end
end

function modifier_arc_warden_spark_wraith_lua:OnDestroy()
	if not IsServer() then return end
	RemoveFOWViewer(self:GetParent():GetTeamNumber(), self.fow)
	StopSoundOn("Hero_ArcWarden.SparkWraith.Loop", self:GetParent())
end

modifier_arc_warden_spark_wraith_lua_slow = class({})
function modifier_arc_warden_spark_wraith_lua_slow:IsHidden() return false end
function modifier_arc_warden_spark_wraith_lua_slow:IsDebuff() return true end
function modifier_arc_warden_spark_wraith_lua_slow:IsPurgable() return true end
function modifier_arc_warden_spark_wraith_lua_slow:IsPurgeException() return false end
function modifier_arc_warden_spark_wraith_lua_slow:IsStunDebuff() return false end
function modifier_arc_warden_spark_wraith_lua_slow:RemoveOnDeath() return true end
function modifier_arc_warden_spark_wraith_lua_slow:DestroyOnExpire() return true end

function modifier_arc_warden_spark_wraith_lua_slow:OnCreated()
	self.move_speed_slow_pct = self:GetAbility():GetSpecialValueFor("move_speed_slow_pct")
end

function modifier_arc_warden_spark_wraith_lua_slow:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end

function modifier_arc_warden_spark_wraith_lua_slow:GetModifierMoveSpeedBonus_Percentage()
	return -self.move_speed_slow_pct
end

function modifier_arc_warden_spark_wraith_lua_slow:GetEffectName()
	return "particles/items_fx/diffusal_slow.vpcf"
end

function modifier_arc_warden_spark_wraith_lua_slow:GetEffectAttachType()
	return PATTACH_POINT_FOLLOW
end
