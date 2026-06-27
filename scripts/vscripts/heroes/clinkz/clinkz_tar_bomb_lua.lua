LinkLuaModifier( "modifier_clinkz_tar_bomb_lua", "heroes/hero_clinkz/clinkz_tar_bomb_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_clinkz_tar_bomb_lua_aura", "heroes/hero_clinkz/clinkz_tar_bomb_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_clinkz_tar_bomb_lua_aura_effect", "heroes/hero_clinkz/clinkz_tar_bomb_lua.lua", LUA_MODIFIER_MOTION_NONE )

clinkz_tar_bomb_lua = class({})

function clinkz_tar_bomb_lua:GetIntrinsicModifierName()
	return "modifier_clinkz_tar_bomb_lua"
end

function clinkz_tar_bomb_lua:OnSpellStart()
	ProjectileManager:CreateTrackingProjectile({
		Target = self:GetCursorTarget(),
		Source = self:GetCaster(),
		Ability = self,	
		
		EffectName = ParticleManager:GetParticleReplacement("particles/units/heroes/hero_clinkz/clinkz_tar_bomb_projectile.vpcf", self:GetCaster()),
		iMoveSpeed = self:GetSpecialValueFor("projectile_speed"),
		iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_2,

		bDrawsOnMinimap = false,
		bVisibleToEnemies = true,
	})
end

function clinkz_tar_bomb_lua:OnProjectileHit(hTarget, vLocation)
	if not hTarget then return end

	ApplyDamage({
		victim = hTarget,
		attacker = self:GetCaster(),
		damage = self:GetSpecialValueFor("impact_damage"),
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = DOTA_DAMAGE_FLAG_NONE,
		ability = self
	})
	self:GetCaster():ArchersAttack(hTarget)
	local duration = self:GetSpecialValueFor("ground_duration")
	
	CreateModifierThinker(self:GetCaster(), self, "modifier_clinkz_tar_bomb_lua_aura", {duration = duration}, vLocation, self:GetCaster():GetTeamNumber(), false)
end

modifier_clinkz_tar_bomb_lua_aura = class({})
function modifier_clinkz_tar_bomb_lua_aura:IsHidden() return true end
function modifier_clinkz_tar_bomb_lua_aura:IsDebuff() return false end
function modifier_clinkz_tar_bomb_lua_aura:IsPurgable() return false end
function modifier_clinkz_tar_bomb_lua_aura:IsPurgeException() return false end
function modifier_clinkz_tar_bomb_lua_aura:IsStunDebuff() return false end
function modifier_clinkz_tar_bomb_lua_aura:RemoveOnDeath() return false end
function modifier_clinkz_tar_bomb_lua_aura:DestroyOnExpire() return true end

function modifier_clinkz_tar_bomb_lua_aura:OnCreated()
	self.radius = self:GetAbility():GetSpecialValueFor("radius")

	if not IsServer() then return end

	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_clinkz/clinkz_tar_bomb_thinker.vpcf", PATTACH_WORLDORIGIN, self:GetParent())
	ParticleManager:SetParticleControl(pcf, 0, self:GetParent():GetAbsOrigin())
	ParticleManager:SetParticleControl(pcf, 5, Vector(self.radius, self.radius, self.radius))
end

function modifier_clinkz_tar_bomb_lua_aura:OnDestroy()
	if not IsServer() then return end
	
	UTIL_Remove(self:GetParent())
end

function modifier_clinkz_tar_bomb_lua_aura:IsAura() return true end
function modifier_clinkz_tar_bomb_lua_aura:GetModifierAura() return "modifier_clinkz_tar_bomb_lua_aura_effect" end
function modifier_clinkz_tar_bomb_lua_aura:GetAuraRadius() return self.radius end
function modifier_clinkz_tar_bomb_lua_aura:GetAuraDuration() return 0.5 end
function modifier_clinkz_tar_bomb_lua_aura:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_clinkz_tar_bomb_lua_aura:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_clinkz_tar_bomb_lua_aura:GetAuraSearchFlags() return 0 end

modifier_clinkz_tar_bomb_lua_aura_effect = class({})
function modifier_clinkz_tar_bomb_lua_aura_effect:IsHidden() return false end
function modifier_clinkz_tar_bomb_lua_aura_effect:IsDebuff() return true end
function modifier_clinkz_tar_bomb_lua_aura_effect:IsPurgable() return false end
function modifier_clinkz_tar_bomb_lua_aura_effect:IsPurgeException() return false end
function modifier_clinkz_tar_bomb_lua_aura_effect:IsStunDebuff() return false end
function modifier_clinkz_tar_bomb_lua_aura_effect:RemoveOnDeath() return true end
function modifier_clinkz_tar_bomb_lua_aura_effect:DestroyOnExpire() return true end

function modifier_clinkz_tar_bomb_lua_aura_effect:GetEffectName()
	return "particles/units/heroes/hero_clinkz/clinkz_tar_bomb_debuff.vpcf"
end

function modifier_clinkz_tar_bomb_lua_aura_effect:GetEffectAttachType()
	return PATTACH_POINT_FOLLOW
end

modifier_clinkz_tar_bomb_lua = class({})
function modifier_clinkz_tar_bomb_lua:IsHidden() return true end
function modifier_clinkz_tar_bomb_lua:IsDebuff() return false end
function modifier_clinkz_tar_bomb_lua:IsPurgable() return false end
function modifier_clinkz_tar_bomb_lua:IsPurgeException() return false end
function modifier_clinkz_tar_bomb_lua:IsStunDebuff() return false end
function modifier_clinkz_tar_bomb_lua:RemoveOnDeath() return false end
function modifier_clinkz_tar_bomb_lua:DestroyOnExpire() return false end

function modifier_clinkz_tar_bomb_lua:OnCreated()
	self.damage_bonus = self:GetAbility():GetSpecialValueFor("damage_bonus")
end

function modifier_clinkz_tar_bomb_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL
	}
end

function modifier_clinkz_tar_bomb_lua:GetModifierProcAttack_BonusDamage_Physical(data)
	if data and data.target and data.target:HasModifier("modifier_clinkz_tar_bomb_lua_aura_effect") then
		return self.damage_bonus
	end
end