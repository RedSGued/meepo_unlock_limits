LinkLuaModifier( "modifier_clinkz_strafe_lua", "heroes/hero_clinkz/clinkz_strafe_lua.lua", LUA_MODIFIER_MOTION_NONE )

clinkz_strafe_lua = class({})

function clinkz_strafe_lua:OnSpellStart()
	self:GetCaster():ApplyArchers(self:GetCaster(), self, "modifier_clinkz_strafe_lua", {duration = self:GetSpecialValueFor("duration")})

	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_clinkz_strafe_lua", {duration = self:GetSpecialValueFor("duration")})
end

modifier_clinkz_strafe_lua = class({})
function modifier_clinkz_strafe_lua:IsHidden() return false end
function modifier_clinkz_strafe_lua:IsDebuff() return false end
function modifier_clinkz_strafe_lua:IsPurgable() return false end
function modifier_clinkz_strafe_lua:IsPurgeException() return false end
function modifier_clinkz_strafe_lua:IsStunDebuff() return false end
function modifier_clinkz_strafe_lua:RemoveOnDeath() return true end
function modifier_clinkz_strafe_lua:DestroyOnExpire() return true end

function modifier_clinkz_strafe_lua:OnCreated()
	if self:GetParent() ~= self:GetCaster() then
		local archer_attack_speed_pct = self:GetAbility():GetSpecialValueFor("archer_attack_speed_pct") / 100
		self.attack_speed_bonus = self:GetAbility():GetSpecialValueFor("attack_speed_bonus") * archer_attack_speed_pct
	else
		self.attack_speed_bonus = self:GetAbility():GetSpecialValueFor("attack_speed_bonus")
	end
	self.attack_range_bonus = self:GetAbility():GetSpecialValueFor("attack_range_bonus")
	if not IsServer() then return end

	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_clinkz/clinkz_strafe.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	self:AddParticle(pcf, false, false, -1, false, false)
end

function modifier_clinkz_strafe_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS
	}
end

function modifier_clinkz_strafe_lua:GetModifierAttackSpeedBonus_Constant()
	return self.attack_speed_bonus
end

function modifier_clinkz_strafe_lua:GetModifierAttackRangeBonus()
	return self.attack_range_bonus
end

-- particles/units/heroes/hero_clinkz/clinkz_strafe.vpcf -- на герое и на скелетах

-- particles/units/heroes/hero_clinkz/clinkz_tar_bomb_projectile.vpcf
-- particles/units/heroes/hero_clinkz/clinkz_tar_bomb_debuff.vpcf

-- particles/units/heroes/hero_clinkz/clinkz_tar_bomb_thinker.vpcf

-- particles/units/heroes/hero_clinkz/clinkz_burning_army_ambient.vpcf
-- particles/units/heroes/hero_clinkz/clinkz_death_pact.vpcf
-- particles/units/heroes/hero_clinkz/clinkz_death_pact_buff.vpcf



-- particles/units/heroes/hero_clinkz/clinkz_burning_army.vpcf -- на герое и на скелетах
-- particles/units/heroes/hero_clinkz/clinkz_burning_army_start.vpcf -- на скелетах