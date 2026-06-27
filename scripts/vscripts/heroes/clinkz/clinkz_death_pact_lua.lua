LinkLuaModifier( "modifier_clinkz_death_pact_lua", "heroes/hero_clinkz/clinkz_death_pact_lua.lua", LUA_MODIFIER_MOTION_NONE )

clinkz_death_pact_lua = class({})

function clinkz_death_pact_lua:CastFilterResultTarget(hTarget)
	if hTarget:GetClassname() == "npc_dota_clinkz_skeleton_archer" then
		return UF_SUCCESS
	end
	return UnitFilter(hTarget, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_CAN_BE_SEEN, self:GetCaster():GetTeamNumber())
end

function clinkz_death_pact_lua:OnSpellStart()
	self:GetCaster():CreateArcher(self:GetCursorPosition())
	self:GetCursorTarget():Kill(self, self:GetCaster())
	local part = ParticleManager:CreateParticle("particles/units/heroes/hero_clinkz/clinkz_death_pact.vpcf", PATTACH_ABSORIGIN, self:GetCursorTarget())
	ParticleManager:SetParticleControlEnt(part, 1, self:GetCaster(), PATTACH_ABSORIGIN, "", self:GetCaster():GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(part)

	self:GetCaster():EmitSound("Hero_Clinkz.DeathPact.Cast")
	self:GetCursorTarget():EmitSound("Hero_Clinkz.DeathPact")

	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_clinkz_death_pact_lua", {duration = self:GetSpecialValueFor("duration")})
end

modifier_clinkz_death_pact_lua = class({})
function modifier_clinkz_death_pact_lua:IsHidden() return false end
function modifier_clinkz_death_pact_lua:IsDebuff() return false end
function modifier_clinkz_death_pact_lua:IsPurgable() return false end
function modifier_clinkz_death_pact_lua:IsPurgeException() return false end
function modifier_clinkz_death_pact_lua:IsStunDebuff() return false end
function modifier_clinkz_death_pact_lua:RemoveOnDeath() return true end
function modifier_clinkz_death_pact_lua:DestroyOnExpire() return true end
function modifier_clinkz_death_pact_lua:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_clinkz_death_pact_lua:OnCreated()
	self.health_gain = self:GetAbility():GetSpecialValueFor("health_gain")
	if not IsServer() then return end
end

function modifier_clinkz_death_pact_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEALTH_BONUS
	}
end

function modifier_clinkz_death_pact_lua:GetModifierHealthBonus()
	return self.health_gain
end

function modifier_clinkz_death_pact_lua:GetEffectName()
	return "particles/units/heroes/hero_clinkz/clinkz_death_pact_buff.vpcf"
end

function modifier_clinkz_death_pact_lua:GetEffectAttachType()
	return PATTACH_POINT_FOLLOW
end