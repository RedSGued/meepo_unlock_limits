LinkLuaModifier( "modifier_arc_warden_flux_lua", "heroes/arc_warden/arc_warden_flux_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_arc_warden_flux_lua_fix_wards", "heroes/arc_warden/arc_warden_flux_lua.lua", LUA_MODIFIER_MOTION_NONE )

arc_warden_flux_lua = class({})

function arc_warden_flux_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "arc_warden_flux_30lvl"
	end
	return "arc_warden_flux"
end

function arc_warden_flux_lua:OnUpgrade()
	if self:bIsUpgraded() then
		local abi = self:GetCaster():FindAbilityByName("arc_warden_change_team")
		if abi then
			abi:SetHidden(false)
			abi:SetLevel(1)
		end
		CustomGameEventManager:Send_ServerToAllClients("second_inventory_position_update", {})
	end
end

function arc_warden_flux_lua:OnSpellStart()
		CustomGameEventManager:Send_ServerToAllClients("second_inventory_position_update", {})
	EmitSoundOn("Hero_ArcWarden.Flux.Cast", self:GetCursorTarget())
	local nfx = ParticleManager:CreateParticle("particles/units/heroes/hero_arc_warden/arc_warden_flux_cast.vpcf", PATTACH_POINT, self:GetCaster())
	ParticleManager:SetParticleControlEnt(nfx, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetCaster():GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(nfx, 1, self:GetCursorTarget(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCursorTarget():GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(nfx, 2, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack2", self:GetCaster():GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nfx)
	if self:GetCursorTarget():TriggerSpellAbsorb(self) then return end
	self:GetCursorTarget():AddNewModifier(self:GetCaster(), self, "modifier_arc_warden_flux_lua", {duration = self:GetSpecialValueFor("duration") * (1 - self:GetCursorTarget():GetStatusResistance())})
end

function arc_warden_flux_lua:GetIntrinsicModifierName()
	-- return "modifier_arc_warden_flux_lua_fix_wards"
end

modifier_arc_warden_flux_lua = class({})
function modifier_arc_warden_flux_lua:IsHidden() return false end
function modifier_arc_warden_flux_lua:IsDebuff() return true end
function modifier_arc_warden_flux_lua:IsPurgable() return true end
function modifier_arc_warden_flux_lua:IsPurgeException() return false end
function modifier_arc_warden_flux_lua:IsStunDebuff() return false end
function modifier_arc_warden_flux_lua:RemoveOnDeath() return true end
function modifier_arc_warden_flux_lua:DestroyOnExpire() return true end

function modifier_arc_warden_flux_lua:OnCreated()
	self.think_interval = self:GetAbility():GetSpecialValueFor("think_interval")
	self.search_radius = self:GetAbility():GetSpecialValueFor("search_radius")
	self.damage_per_second = self:GetAbility():GetSpecialValueFor("damage_per_second") * self.think_interval
	self.move_speed_slow_pct = self:GetAbility():GetSpecialValueFor("move_speed_slow_pct")
	if not IsServer() then return end
	EmitSoundOn("Hero_ArcWarden.Flux.Target", self:GetParent())

	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_arc_warden/arc_warden_flux_tgt.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	self:AddParticle(pcf, false, false, -1, false, false)

	self:StartIntervalThink(self.think_interval)
end

function modifier_arc_warden_flux_lua:OnIntervalThink()
	local units = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.search_radius, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
	if #units > 1 then 
		self:GetParent():RemoveModifierByName("modifier_arc_warden_flux_alone")
		return 
	end
	if not self:GetParent():HasModifier("modifier_arc_warden_flux_alone") and self:GetAbility():GetSpecialValueFor("applies_silence") == 1 then
		self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_arc_warden_flux_alone", {duration = self:GetRemainingTime()})
	end
	ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = self.damage_per_second,
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = DOTA_DAMAGE_FLAG_NONE,
		ability = self:GetAbility()
	})
end

function modifier_arc_warden_flux_lua:OnDestroy()
	if not IsServer() then return end
	StopSoundOn("Hero_ArcWarden.Flux.Target", self:GetParent())
end

function modifier_arc_warden_flux_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end

function modifier_arc_warden_flux_lua:GetModifierMoveSpeedBonus_Percentage()
	return -self.move_speed_slow_pct
end

modifier_arc_warden_flux_lua_fix_wards = class({})
function modifier_arc_warden_flux_lua_fix_wards:IsHidden() return true end
function modifier_arc_warden_flux_lua_fix_wards:IsDebuff() return false end
function modifier_arc_warden_flux_lua_fix_wards:IsPurgable() return false end
function modifier_arc_warden_flux_lua_fix_wards:IsPurgeException() return false end
function modifier_arc_warden_flux_lua_fix_wards:IsStunDebuff() return false end
function modifier_arc_warden_flux_lua_fix_wards:RemoveOnDeath() return false end
function modifier_arc_warden_flux_lua_fix_wards:DestroyOnExpire() return false end

function modifier_arc_warden_flux_lua_fix_wards:OnCreated()
	if not IsServer() then return end
	self:StartIntervalThink(FrameTime())
end

function modifier_arc_warden_flux_lua_fix_wards:OnIntervalThink()
	local target = self:GetParent():GetAttackTarget()
	if target and target:GetUnitName() == "npc_dota_observer_wards" and self:GetParent():GetPlayerOwnerID() == target:GetPlayerOwnerID() then
		if target:GetTeamNumber() ~= self:GetParent():GetTeamNumber() then
			local player = PlayerResource:GetPlayer(self:GetParent():GetPlayerOwnerID())
            CustomGameEventManager:Send_ServerToPlayer(player, "CreateIngameErrorMessage", {message = "#dota_hud_error_cant_broke_self_wards"})
			self:GetParent():Hold()
		end
	end
end