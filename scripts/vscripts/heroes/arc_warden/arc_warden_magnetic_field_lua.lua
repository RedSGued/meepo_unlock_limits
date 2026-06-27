LinkLuaModifier( "modifier_arc_warden_magnetic_field_lua", "heroes/arc_warden/arc_warden_magnetic_field_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_arc_warden_magnetic_field_lua_intr", "heroes/arc_warden/arc_warden_magnetic_field_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_arc_warden_magnetic_field_lua_shard", "heroes/arc_warden/arc_warden_magnetic_field_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_arc_warden_magnetic_field_lua_shard_effect", "heroes/arc_warden/arc_warden_magnetic_field_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_arc_warden_magnetic_field_lua_effect", "heroes/arc_warden/arc_warden_magnetic_field_lua.lua", LUA_MODIFIER_MOTION_NONE )

arc_warden_magnetic_field_lua = class({})

function arc_warden_magnetic_field_lua:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_arc_warden/arc_warden_magnetic_passive.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_arc_warden/arc_warden_magnetic_tempest_passive.vpcf", context)
end

function arc_warden_magnetic_field_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "arc_warden_magnetic_field_30lvl"
	end
	return "arc_warden_magnetic_field"
end

function arc_warden_magnetic_field_lua:GetIntrinsicModifierName()
	if self:bIsUpgraded() then
		return "modifier_arc_warden_magnetic_field_lua_intr"
	end
end

function arc_warden_magnetic_field_lua:OnSpellStart()
	local cast_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_arc_warden/arc_warden_magnetic_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
    ParticleManager:ReleaseParticleIndex(cast_particle)
	CreateModifierThinker(self:GetCaster(), self, "modifier_arc_warden_magnetic_field_lua", {duration = self:GetSpecialValueFor("duration")}, self:GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
	if self:GetSpecialValueFor("rune_pull_radius") > 0 then
		CreateModifierThinker(self:GetCaster(), self, "modifier_arc_warden_magnetic_field_thinker_rune_magnet", {duration = self:GetSpecialValueFor("duration")}, self:GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
	end
end

modifier_arc_warden_magnetic_field_lua_intr = class({})
function modifier_arc_warden_magnetic_field_lua_intr:IsHidden() return true end
function modifier_arc_warden_magnetic_field_lua_intr:IsDebuff() return false end
function modifier_arc_warden_magnetic_field_lua_intr:IsPurgable() return false end
function modifier_arc_warden_magnetic_field_lua_intr:IsPurgeException() return false end
function modifier_arc_warden_magnetic_field_lua_intr:IsStunDebuff() return false end
function modifier_arc_warden_magnetic_field_lua_intr:RemoveOnDeath() return false end
function modifier_arc_warden_magnetic_field_lua_intr:DestroyOnExpire() return false end

function modifier_arc_warden_magnetic_field_lua_intr:OnCreated()
	if not IsServer() then return end
	local point = self:GetParent():GetAbsOrigin()
	self.radius = self:GetAbility():GetSpecialValueFor("radius")
	
	if self:GetCaster():HasModifier("modifier_item_aghanims_shard") then
		self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_arc_warden_magnetic_field_distortion_aura", {duration = self:GetDuration()})
		self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_arc_warden_magnetic_field_lua_shard", {duration = self:GetDuration()})
	end
	-- if self:GetAbility():GetSpecialValueFor("facet_picture") == 0 then
		self.magnetic_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_arc_warden/arc_warden_magnetic_passive.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
		ParticleManager:SetParticleControl(self.magnetic_particle, 1, Vector(self.radius, 1, 1))
		self:AddParticle(self.magnetic_particle, false, false, 1, false, false)
	-- else
	-- 	self.magnetic_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_arc_warden/arc_warden_magnetic_tempest_passive.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	-- 	ParticleManager:SetParticleControl(self.magnetic_particle, 1, Vector(self.radius, 1, 1))
	-- 	self:AddParticle(self.magnetic_particle, false, false, 1, false, false)
	-- end
	EmitSoundOn("Hero_ArcWarden.MagneticField.Cast", self:GetParent())
	EmitSoundOn("Hero_ArcWarden.MagneticField", self:GetParent())
end

function modifier_arc_warden_magnetic_field_lua_intr:OnRefresh()
	local point = self:GetParent():GetAbsOrigin()
	self.radius = self:GetAbility():GetSpecialValueFor("radius")
	
	if self:GetCaster():HasModifier("modifier_item_aghanims_shard") then
		self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_arc_warden_magnetic_field_distortion_aura", {duration = self:GetDuration()})
		self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_arc_warden_magnetic_field_lua_shard", {duration = self:GetDuration()})
	end
end

function modifier_arc_warden_magnetic_field_lua_intr:IsAura() return true end
function modifier_arc_warden_magnetic_field_lua_intr:GetModifierAura() return "modifier_arc_warden_magnetic_field_lua_effect" end
function modifier_arc_warden_magnetic_field_lua_intr:GetAuraRadius() return self.radius end
function modifier_arc_warden_magnetic_field_lua_intr:GetAuraDuration() return 0.5 end
function modifier_arc_warden_magnetic_field_lua_intr:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_arc_warden_magnetic_field_lua_intr:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end
function modifier_arc_warden_magnetic_field_lua_intr:GetAuraSearchFlags() return 0 end

modifier_arc_warden_magnetic_field_lua = class({})
function modifier_arc_warden_magnetic_field_lua:IsHidden() return true end
function modifier_arc_warden_magnetic_field_lua:IsDebuff() return false end
function modifier_arc_warden_magnetic_field_lua:IsPurgable() return false end
function modifier_arc_warden_magnetic_field_lua:IsPurgeException() return false end
function modifier_arc_warden_magnetic_field_lua:IsStunDebuff() return false end
function modifier_arc_warden_magnetic_field_lua:RemoveOnDeath() return true end
function modifier_arc_warden_magnetic_field_lua:DestroyOnExpire() return true end

function modifier_arc_warden_magnetic_field_lua:OnCreated()
	if not IsServer() then return end
	local point = self:GetParent():GetAbsOrigin()
	self.radius = self:GetAbility():GetSpecialValueFor("radius")
	if self:GetCaster():HasModifier("modifier_item_aghanims_shard") then
		self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_arc_warden_magnetic_field_distortion_aura", {duration = self:GetDuration()})
		self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_arc_warden_magnetic_field_lua_shard", {duration = self:GetDuration()})
	end
	-- if self:GetAbility():GetSpecialValueFor("facet_picture") == 0 then
		self.magnetic_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_arc_warden/arc_warden_magnetic.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
		ParticleManager:SetParticleControl(self.magnetic_particle, 1, Vector(self.radius, 1, 1))
		self:AddParticle(self.magnetic_particle, false, false, 1, false, false)
	-- else
	-- 	self.magnetic_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_arc_warden/arc_warden_magnetic_tempest.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	-- 	ParticleManager:SetParticleControl(self.magnetic_particle, 1, Vector(self.radius, 1, 1))
	-- 	self:AddParticle(self.magnetic_particle, false, false, 1, false, false)
	-- end
	EmitSoundOn("Hero_ArcWarden.MagneticField.Cast", self:GetParent())
	EmitSoundOn("Hero_ArcWarden.MagneticField", self:GetParent())
	-- if self:GetAbility():GetSpecialValueFor("facet_picture") == 0 then
	-- 	local targets = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), point, nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	-- 	for _,target in pairs(targets) do 
	-- 		local enemy_direction = (target:GetOrigin() - point):Normalized()
	-- 		local point = point + enemy_direction*(self.radius + 25) 
	-- 		local distance = (point - target:GetAbsOrigin()):Length2D()
	-- 		target:AddNewModifier(self:GetCaster(), self,
	-- 		"modifier_generic_knockback_lua",
	-- 		{
	-- 			duration = 0.2,
	-- 			distance = distance,
	-- 			height = 0,
	-- 			direction_x = enemy_direction.x,
	-- 			direction_y = enemy_direction.y,
	-- 		})
	-- 	end
	-- end
end

function modifier_arc_warden_magnetic_field_lua:OnDestroy()
	if not IsServer() then return end
	StopSoundOn("Hero_ArcWarden.MagneticField", self:GetParent())
	UTIL_Remove(self:GetParent())
end

function modifier_arc_warden_magnetic_field_lua:IsAura() return true end
function modifier_arc_warden_magnetic_field_lua:GetModifierAura() return "modifier_arc_warden_magnetic_field_lua_effect" end
function modifier_arc_warden_magnetic_field_lua:GetAuraRadius() return self.radius end
function modifier_arc_warden_magnetic_field_lua:GetAuraDuration() return 0.5 end
function modifier_arc_warden_magnetic_field_lua:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_arc_warden_magnetic_field_lua:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end
function modifier_arc_warden_magnetic_field_lua:GetAuraSearchFlags() return 0 end

modifier_arc_warden_magnetic_field_lua_effect = class({})
function modifier_arc_warden_magnetic_field_lua_effect:IsHidden() return false end
function modifier_arc_warden_magnetic_field_lua_effect:IsDebuff() return false end
function modifier_arc_warden_magnetic_field_lua_effect:IsPurgable() return false end
function modifier_arc_warden_magnetic_field_lua_effect:IsPurgeException() return false end
function modifier_arc_warden_magnetic_field_lua_effect:IsStunDebuff() return false end
function modifier_arc_warden_magnetic_field_lua_effect:RemoveOnDeath() return true end
function modifier_arc_warden_magnetic_field_lua_effect:DestroyOnExpire() return true end
function modifier_arc_warden_magnetic_field_lua_effect:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_arc_warden_magnetic_field_lua_effect:OnCreated()
	-- if self:GetAbility():GetSpecialValueFor("facet_picture") == 0 then
		self.evasion_chance = self:GetAbility():GetSpecialValueFor("evasion_chance")
		self.attack_speed_bonus = self:GetAbility():GetSpecialValueFor("attack_speed_bonus")
		-- self.attack_range_bonus = self:GetAbility():GetSpecialValueFor("attack_range_bonus")
		-- self.attack_damage_bonus = self:GetAbility():GetSpecialValueFor("attack_damage_bonus")
	-- else
		-- self.evasion_chance = self:GetAbility():GetSpecialValueFor("evasion_chance")
		-- self.attack_speed_bonus = self:GetAbility():GetSpecialValueFor("attack_speed_bonus")
		-- self.attack_range_bonus = self:GetAbility():GetSpecialValueFor("attack_range_bonus")
		-- self.attack_damage_bonus = self:GetAbility():GetSpecialValueFor("attack_damage_bonus")
	-- end
	self.radius = self:GetAbility():GetSpecialValueFor("radius")
end

function modifier_arc_warden_magnetic_field_lua_effect:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_EVASION_CONSTANT,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,

		-- MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
		-- MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE
	}
end

function modifier_arc_warden_magnetic_field_lua_effect:GetModifierEvasion_Constant(params)
    if not self:GetAuraOwner() then return end 
    if params.attacker and (params.attacker:GetAbsOrigin() - self:GetAuraOwner():GetAbsOrigin()):Length2D() > self.radius then
        return self.evasion_chance
    end
end

function modifier_arc_warden_magnetic_field_lua_effect:GetModifierAttackSpeedBonus_Constant()
	return self.attack_speed_bonus
end

-- function modifier_arc_warden_magnetic_field_lua_effect:GetModifierAttackRangeBonus()
-- 	return self.attack_range_bonus
-- end

-- function modifier_arc_warden_magnetic_field_lua_effect:GetModifierPreAttack_BonusDamage()
-- 	return self.attack_damage_bonus
-- end

modifier_arc_warden_magnetic_field_lua_shard = class({})
function modifier_arc_warden_magnetic_field_lua_shard:IsHidden() return true end
function modifier_arc_warden_magnetic_field_lua_shard:IsDebuff() return false end
function modifier_arc_warden_magnetic_field_lua_shard:IsPurgable() return false end
function modifier_arc_warden_magnetic_field_lua_shard:IsPurgeException() return false end
function modifier_arc_warden_magnetic_field_lua_shard:IsStunDebuff() return false end
function modifier_arc_warden_magnetic_field_lua_shard:RemoveOnDeath() return true end
function modifier_arc_warden_magnetic_field_lua_shard:DestroyOnExpire() return true end

function modifier_arc_warden_magnetic_field_lua_shard:OnCreated()
	if not IsServer() then return end
	self.radius = self:GetAbility():GetSpecialValueFor("radius")
end

function modifier_arc_warden_magnetic_field_lua_shard:IsAura() return true end
function modifier_arc_warden_magnetic_field_lua_shard:GetModifierAura() return "modifier_arc_warden_magnetic_field_lua_shard_effect" end
function modifier_arc_warden_magnetic_field_lua_shard:GetAuraRadius() return self.radius end
function modifier_arc_warden_magnetic_field_lua_shard:GetAuraDuration() return 0.5 end
function modifier_arc_warden_magnetic_field_lua_shard:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_arc_warden_magnetic_field_lua_shard:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_arc_warden_magnetic_field_lua_shard:GetAuraSearchFlags() return 0 end

modifier_arc_warden_magnetic_field_lua_shard_effect = class({})
function modifier_arc_warden_magnetic_field_lua_shard_effect:IsHidden() return false end
function modifier_arc_warden_magnetic_field_lua_shard_effect:IsDebuff() return true end
function modifier_arc_warden_magnetic_field_lua_shard_effect:IsPurgable() return false end
function modifier_arc_warden_magnetic_field_lua_shard_effect:IsPurgeException() return false end
function modifier_arc_warden_magnetic_field_lua_shard_effect:IsStunDebuff() return false end
function modifier_arc_warden_magnetic_field_lua_shard_effect:RemoveOnDeath() return true end
function modifier_arc_warden_magnetic_field_lua_shard_effect:DestroyOnExpire() return true end

function modifier_arc_warden_magnetic_field_lua_shard_effect:OnCreated()
	self.shard_slow_pct = self:GetAbility():GetSpecialValueFor("shard_slow_pct")
end

function modifier_arc_warden_magnetic_field_lua_shard_effect:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end

function modifier_arc_warden_magnetic_field_lua_shard_effect:GetModifierMoveSpeedBonus_Percentage()
	return -self.shard_slow_pct
end