LinkLuaModifier( "modifier_ability_npc_hg_locker_pulse", "abilities/units/hg_locker/ability_npc_hg_locker_pulse.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ability_npc_hg_locker_pulse_intrin", "abilities/units/hg_locker/ability_npc_hg_locker_pulse.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ability_npc_hg_locker_pulse_out_of_soul", "abilities/units/hg_locker/ability_npc_hg_locker_pulse.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ability_npc_hg_locker_pulse_soul_buff", "abilities/units/hg_locker/ability_npc_hg_locker_pulse.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_hg_locker_pulse = class({})

function ability_npc_hg_locker_pulse:OnSpellStart()
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_ability_npc_hg_locker_pulse", {duration = self:GetSpecialValueFor("charge_duration")})
end

function ability_npc_hg_locker_pulse:GetIntrinsicModifierName()
	return 'modifier_ability_npc_hg_locker_pulse_intrin'
end

modifier_ability_npc_hg_locker_pulse_intrin = class({})
function modifier_ability_npc_hg_locker_pulse_intrin:IsHidden() return true end
function modifier_ability_npc_hg_locker_pulse_intrin:IsDebuff() return false end
function modifier_ability_npc_hg_locker_pulse_intrin:IsPurgable() return false end
function modifier_ability_npc_hg_locker_pulse_intrin:IsPurgeException() return false end
function modifier_ability_npc_hg_locker_pulse_intrin:IsStunDebuff() return false end
function modifier_ability_npc_hg_locker_pulse_intrin:RemoveOnDeath() return false end
function modifier_ability_npc_hg_locker_pulse_intrin:DestroyOnExpire() return false end

function modifier_ability_npc_hg_locker_pulse_intrin:OnCreated()
	self.stage = 90
	if not IsServer() then return end
end

function modifier_ability_npc_hg_locker_pulse_intrin:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MIN_HEALTH,
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
	}
end

function modifier_ability_npc_hg_locker_pulse_intrin:CustomOnTakeDamage(data)
	if data.unit == self:GetParent() then
		if self:GetParent():GetHealthPercent() < (self.stage + 1) then
			self:GetAbility():OnSpellStart()
			self.stage = self.stage - 10
		end
	end
end

function modifier_ability_npc_hg_locker_pulse_intrin:GetMinHealth()
	return max(self.stage * self:GetParent():GetMaxHealth() / 100, 0)
end

function modifier_ability_npc_hg_locker_pulse_intrin:GetModifierIncomingDamage_Percentage(data)
	if (data.attacker:GetAbsOrigin() - data.target:GetAbsOrigin()):Length2D() > 900 then
		ApplyDamage({
			victim = data.attacker,
			attacker = data.target,
			damage = data.original_damage,
			damage_type = data.damage_type,
			damage_flags = DOTA_DAMAGE_FLAG_REFLECTION,
		})
		return -9999
	end
end

modifier_ability_npc_hg_locker_pulse = class({})
function modifier_ability_npc_hg_locker_pulse:IsHidden() return true end
function modifier_ability_npc_hg_locker_pulse:IsDebuff() return false end
function modifier_ability_npc_hg_locker_pulse:IsPurgable() return false end
function modifier_ability_npc_hg_locker_pulse:IsPurgeException() return false end
function modifier_ability_npc_hg_locker_pulse:IsStunDebuff() return false end
function modifier_ability_npc_hg_locker_pulse:RemoveOnDeath() return true end
function modifier_ability_npc_hg_locker_pulse:DestroyOnExpire() return true end

function modifier_ability_npc_hg_locker_pulse:OnCreated()
	if not IsServer() then return end
	self:GetCaster():RemoveModifierByName("modifier_ability_npc_hg_locker_laser")
	self:GetCaster():StartGestureWithFadeAndPlaybackRate(ACT_DOTA_CAST_ABILITY_1, 3, 1, 8)
	self.pusle_duration = 0.5
	self.radius = self:GetAbility():GetSpecialValueFor("radius")
	local pcf = ParticleManager:CreateParticle("particles/building_locker/energy_collect_sparks.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControl(pcf, 0, self:GetParent():GetAbsOrigin())
	ParticleManager:SetParticleControl(pcf, 1, self:GetParent():GetAbsOrigin())
	ParticleManager:SetParticleControl(pcf, 3, Vector(self.radius,self.pusle_duration,self:GetRemainingTime()))
	self:AddParticle(pcf, false, false, -1, false, false)
end

function modifier_ability_npc_hg_locker_pulse:OnDestroy()
	if not IsServer() then return end
	self:GetCaster():FindAbilityByName("ability_npc_hg_locker_laser"):RefreshIntrinsicModifier()
	local parent = self:GetParent()
	-- Timers:CreateTimer(2,function()
		parent:RemoveGesture(ACT_DOTA_CAST_ABILITY_1)
	-- end)
    local pulse = self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_generic_ring_lua", {
		end_radius = self.radius, 
		speed = self.radius / self.pusle_duration, 
		target_team = DOTA_UNIT_TARGET_TEAM_ENEMY,
		target_type = DOTA_UNIT_TARGET_HERO
	} )
	local caster = self:GetCaster()
	local abi = self:GetAbility()
	pulse:SetCallback( function( enemy )
		if enemy:GetUnitName() ~= "npc_soul_unit" then
        	enemy:AddNewModifier(caster, abi, "modifier_ability_npc_hg_locker_pulse_out_of_soul", {})
		end
    end)
end

function modifier_ability_npc_hg_locker_pulse:CheckState()
	return {
		[MODIFIER_STATE_INVULNERABLE] = true
	}
end

modifier_ability_npc_hg_locker_pulse_out_of_soul = class({})
function modifier_ability_npc_hg_locker_pulse_out_of_soul:IsHidden() return false end
function modifier_ability_npc_hg_locker_pulse_out_of_soul:IsDebuff() return true end
function modifier_ability_npc_hg_locker_pulse_out_of_soul:IsPurgable() return false end
function modifier_ability_npc_hg_locker_pulse_out_of_soul:IsPurgeException() return false end
function modifier_ability_npc_hg_locker_pulse_out_of_soul:IsStunDebuff() return false end
function modifier_ability_npc_hg_locker_pulse_out_of_soul:RemoveOnDeath() return true end
function modifier_ability_npc_hg_locker_pulse_out_of_soul:DestroyOnExpire() return true end

function modifier_ability_npc_hg_locker_pulse_out_of_soul:OnCreated()
	if not IsServer() then return end
	local direction = (self:GetCaster():GetAbsOrigin() - self:GetParent():GetAbsOrigin()):Normalized() * -1
	direction.z = 0
	local soul = CreateUnitByName("npc_soul_unit", self:GetParent():GetAbsOrigin(), false, self:GetParent(), self:GetParent(), self:GetParent():GetTeamNumber())
	soul:SetControllableByPlayer(self:GetParent():GetPlayerOwnerID(), false)
	soul:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_generic_knockback_lua", {
		direction_x = direction.x,
		direction_y = direction.y,
		distance = 500,
		duration = 0.1,
	})
	soul:AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_ability_npc_hg_locker_pulse_soul_buff", {})
end

function modifier_ability_npc_hg_locker_pulse_out_of_soul:CheckState()
	if not IsServer() then return end
	return {
		[MODIFIER_STATE_STUNNED] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
	}
end

function modifier_ability_npc_hg_locker_pulse_out_of_soul:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION
	}
end

function modifier_ability_npc_hg_locker_pulse_out_of_soul:GetOverrideAnimation()
	return ACT_DOTA_DISABLED
end

modifier_ability_npc_hg_locker_pulse_soul_buff = class({})
function modifier_ability_npc_hg_locker_pulse_soul_buff:IsHidden() return true end
function modifier_ability_npc_hg_locker_pulse_soul_buff:IsDebuff() return false end
function modifier_ability_npc_hg_locker_pulse_soul_buff:IsPurgable() return false end
function modifier_ability_npc_hg_locker_pulse_soul_buff:IsPurgeException() return false end
function modifier_ability_npc_hg_locker_pulse_soul_buff:IsStunDebuff() return false end
function modifier_ability_npc_hg_locker_pulse_soul_buff:RemoveOnDeath() return false end
function modifier_ability_npc_hg_locker_pulse_soul_buff:DestroyOnExpire() return true end

function modifier_ability_npc_hg_locker_pulse_soul_buff:OnCreated()
	if not IsServer() then return end
	
	PlayerResource:SetOverrideSelectionEntity(self:GetCaster():GetPlayerOwnerID(), self:GetParent())
	PlayerResource:SetCameraTarget(self:GetCaster():GetPlayerOwnerID(), self:GetParent())
	Timers:CreateTimer(0.1,function()
		PlayerResource:SetCameraTarget(self:GetCaster():GetPlayerOwnerID(), nil)
	end)
	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_wisp/wisp_ambient.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
	self:AddParticle(pcf, false, false, -1, false, false)
	
	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_wisp/wisp_tether_agh.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControlEnt(pcf, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(pcf, 1, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
	self:AddParticle(pcf, false, false, -1, false, false)

	self:StartIntervalThink(0.1)
end

function modifier_ability_npc_hg_locker_pulse_soul_buff:OnIntervalThink()
	if not self:GetCaster():IsAlive() then
		self:Destroy()
	end
	if (self:GetParent():GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Length2D() < 50 then
		self:SetDuration(0.1, false)
		self:StartIntervalThink(-1)
	end
end

function modifier_ability_npc_hg_locker_pulse_soul_buff:OnDestroy()
	if not IsServer() then return end
	self:GetParent():Kill(nil,nil)
	self:GetCaster():RemoveModifierByName("modifier_ability_npc_hg_locker_pulse_out_of_soul")
	PlayerResource:SetOverrideSelectionEntity(self:GetCaster():GetPlayerOwnerID(), self:GetCaster())
	PlayerResource:SetOverrideSelectionEntity(self:GetCaster():GetPlayerOwnerID(), nil)
end

function modifier_ability_npc_hg_locker_pulse_soul_buff:CheckState()
	return {
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
	}
end

function modifier_ability_npc_hg_locker_pulse_out_of_soul:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE
	}
end

function modifier_ability_npc_hg_locker_pulse_out_of_soul:GetModifierMoveSpeed_Absolute()
	return 100
end