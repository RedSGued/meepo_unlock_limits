LinkLuaModifier( "modifier_ability_npc_hg_locker_laser", "abilities/units/hg_locker/ability_npc_hg_locker_laser.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_hg_locker_rotatoin_laser", "abilities/units/hg_locker/ability_npc_hg_locker_laser.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_hg_locker_rotatoin_laser_aura_effect", "abilities/units/hg_locker/ability_npc_hg_locker_laser.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_hg_locker_laser = class({})

function ability_npc_hg_locker_laser:Spawn()
	if not IsServer() then return end
	self:SetLevel(1)
end

function ability_npc_hg_locker_laser:GetLaserRange()
	return self.laser_range
end

function ability_npc_hg_locker_laser:GetDamageAmplify()
	return min((100 - self:GetCaster():GetHealthPercent()) * 0.02 + 1, 4)
end

function ability_npc_hg_locker_laser:GetIntrinsicModifierName()
	return "modifier_ability_npc_hg_locker_laser"
end

function ability_npc_hg_locker_laser:OnOwnerDied()
	map_edge.Unlocks[self:GetCaster():GetTeamNumber()] = true
	self:GetCaster():FindModifierByName("modifier_ability_npc_hg_locker_laser"):Destroy()
end

modifier_ability_npc_hg_locker_laser = class({})
function modifier_ability_npc_hg_locker_laser:IsHidden() return true end
function modifier_ability_npc_hg_locker_laser:IsDebuff() return false end
function modifier_ability_npc_hg_locker_laser:IsPurgable() return false end
function modifier_ability_npc_hg_locker_laser:IsPurgeException() return false end
function modifier_ability_npc_hg_locker_laser:IsStunDebuff() return false end
function modifier_ability_npc_hg_locker_laser:RemoveOnDeath() return false end
function modifier_ability_npc_hg_locker_laser:DestroyOnExpire() return false end

function modifier_ability_npc_hg_locker_laser:OnCreated()
	if not IsServer() then return end
	local thinker_count = 5
	self.IsDecresceRange = false
	self.max_laser_range = 1000
	self.min_laser_range = 500
	self:GetAbility().laser_range = 500
	self.rotate_angle = 0
	self.elapsed_time = 0
	self.rotate_angle_increace_speed = 0
	self.fv = self:GetParent():GetForwardVector()
	self.position = self:GetParent():GetAbsOrigin()

	self:GetParent():SetAngles(0, RandomInt(30, 60), 0)
	self.thinkers = {}
	for i=1,thinker_count do
		local thinker = CreateModifierThinker(self:GetCaster(), self:GetAbility(), "modifier_invulnerable", {}, Vector(0,0,0), self:GetCaster():GetTeamNumber(), false)
		thinker:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_hg_locker_rotatoin_laser", {})
		table.insert(self.thinkers, thinker)
	end
	self:OnIntervalThink()
	self:StartIntervalThink(FrameTime())
end

function modifier_ability_npc_hg_locker_laser:OnIntervalThink()
	self.position = self:GetParent():GetAbsOrigin()
	local direction = self.fv * self:GetAbility():GetLaserRange()
	local start_direction = RotatePosition(Vector(0,0,0), QAngle(0,self.rotate_angle%360,0), direction)

	local animation_time
	if self.IsDecresceRange then
		animation_time = 5
	else
		animation_time = 8
	end

	self.elapsed_time = self.elapsed_time + FrameTime()
	local current_range = easeInOutQuad(self.elapsed_time, self.min_laser_range, self.max_laser_range - self.min_laser_range, 3)
	self:GetAbility().laser_range = current_range
	
	if self.elapsed_time >= animation_time + 1 and self:GetAbility().laser_range > self.max_laser_range or self:GetAbility().laser_range < self.min_laser_range then
		self.IsDecresceRange = not self.IsDecresceRange
		self.elapsed_time = 0
	end

	for i,thinker in pairs(self.thinkers) do
		local position = RotatePosition(Vector(0,0,0), QAngle(0,360 / #self.thinkers * i,0), start_direction) + self.position
		thinker:SetAbsOrigin(GetGroundPosition(position, nil))
	end
	
	self.rotate_angle = self.rotate_angle + 1 + self.rotate_angle_increace_speed
	if self.elapsed_time < animation_time + 1 then
		if self.IsDecresceRange then
			self:GetAbility().laser_range = self:GetAbility().laser_range - 2.5
		else
			self:GetAbility().laser_range = self:GetAbility().laser_range + 2.5
		end
	end
end

function modifier_ability_npc_hg_locker_laser:OnDestroy()
	if not IsServer() then return end
	for i,thinker in pairs(self.thinkers) do
		UTIL_Remove(thinker)
	end
end
-- t - (время с начала анимации)
-- b - (минимальное значени)
-- c - (max - min)
-- d - общее время на анимацию

function easeInOutQuad(t, b, c, d)
	t = t / d * 2
	if t < 1 then
		return c / 2 * t * t + b
	else
		t = t - 1
		return -c / 2 * (t * (t - 2) - 1) + b
	end
end

function easeInQuad(t, b, c, d)
    t = t / d
    return c * t * t + b
end

function easeOutQuad(t, b, c, d)
    t = t / d
    return -c * t * (t - 2) + b
end

modifier_hg_locker_rotatoin_laser = class({})
function modifier_hg_locker_rotatoin_laser:IsHidden() return true end
function modifier_hg_locker_rotatoin_laser:IsDebuff() return false end
function modifier_hg_locker_rotatoin_laser:IsPurgable() return false end
function modifier_hg_locker_rotatoin_laser:IsPurgeException() return false end
function modifier_hg_locker_rotatoin_laser:IsStunDebuff() return false end
function modifier_hg_locker_rotatoin_laser:RemoveOnDeath() return false end
function modifier_hg_locker_rotatoin_laser:DestroyOnExpire() return false end

function modifier_hg_locker_rotatoin_laser:OnCreated()
	if not IsServer() then return end
	Timers:CreateTimer(FrameTime(),function()
		local pcf = ParticleManager:CreateParticle("particles/building_locker/building_locker.vpcf", PATTACH_CUSTOMORIGIN, nil)
		ParticleManager:SetParticleControl(pcf, 0, self:GetCaster():GetAttachmentOrigin(self:GetCaster():ScriptLookupAttachment("glow")))
		ParticleManager:SetParticleControlEnt(pcf, 1, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, nil, self:GetParent():GetAbsOrigin(), true)
		ParticleManager:SetParticleShouldCheckFoW(pcf, true)
		ParticleManager:SetParticleAlwaysSimulate(pcf)
		-- ParticleManager:SetParticleControlEnt(pcf, 2, self:GetCaster(), PATTACH_ABSORIGIN_FOLLOW, "glow", self:GetParent():GetAbsOrigin(), true)
		-- ParticleManager:SetParticleControlEnt(pcf, 9, self:GetCaster(), PATTACH_POINT_FOLLOW, "glow", self:GetCaster():GetAbsOrigin(), true)
		self:AddParticle(pcf, false, false, -1, false, false)
	end)
end

function modifier_hg_locker_rotatoin_laser:CheckState()
	return {
		[MODIFIER_STATE_PROVIDES_VISION] = true
	}
end

function modifier_hg_locker_rotatoin_laser:IsAura() return true end
function modifier_hg_locker_rotatoin_laser:GetModifierAura() return "modifier_hg_locker_rotatoin_laser_aura_effect" end
function modifier_hg_locker_rotatoin_laser:GetAuraRadius() return 150 end
function modifier_hg_locker_rotatoin_laser:GetAuraDuration() return 0.1 end
function modifier_hg_locker_rotatoin_laser:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_hg_locker_rotatoin_laser:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_hg_locker_rotatoin_laser:GetAuraSearchFlags() return 0 end

modifier_hg_locker_rotatoin_laser_aura_effect = class({})
function modifier_hg_locker_rotatoin_laser_aura_effect:IsHidden() return false end
function modifier_hg_locker_rotatoin_laser_aura_effect:IsDebuff() return true end
function modifier_hg_locker_rotatoin_laser_aura_effect:IsPurgable() return false end
function modifier_hg_locker_rotatoin_laser_aura_effect:IsPurgeException() return false end
function modifier_hg_locker_rotatoin_laser_aura_effect:IsStunDebuff() return false end
function modifier_hg_locker_rotatoin_laser_aura_effect:RemoveOnDeath() return true end
function modifier_hg_locker_rotatoin_laser_aura_effect:DestroyOnExpire() return true end
function modifier_hg_locker_rotatoin_laser_aura_effect:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_hg_locker_rotatoin_laser_aura_effect:OnCreated()
	if not IsServer() then return end
	self:OnIntervalThink()
	self:StartIntervalThink(0.1)
end

function modifier_hg_locker_rotatoin_laser_aura_effect:OnIntervalThink()
	ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = 50 + self:GetParent():GetMaxHealth() * 0.01 * self:GetAbility():GetDamageAmplify(),
		damage_type = DAMAGE_TYPE_PURE,
		damage_flags = DOTA_DAMAGE_FLAG_NONE,
		ability = self:GetAbility()
	})
	if self:GetParent():GetHealth() < 10 then
		self:GetParent():Kill(self:GetAbility(), self:GetCaster())
	end
end