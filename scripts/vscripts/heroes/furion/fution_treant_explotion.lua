LinkLuaModifier( "modifier_fution_treant_explotion", "heroes/furion/fution_treant_explotion.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_fution_treant_explotion_damage", "heroes/furion/fution_treant_explotion.lua", LUA_MODIFIER_MOTION_NONE )

fution_treant_explotion = class({})

function fution_treant_explotion:Spawn()
	if not IsServer() then
		return
	end
	self:SetLevel(1)
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_fution_treant_explotion", {})
end

modifier_fution_treant_explotion = class({})
--Classifications template
function modifier_fution_treant_explotion:IsHidden()
	return true
end

function modifier_fution_treant_explotion:IsDebuff()
	return false
end

function modifier_fution_treant_explotion:IsPurgable()
	return false
end

function modifier_fution_treant_explotion:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_fution_treant_explotion:IsStunDebuff()
	return false
end

function modifier_fution_treant_explotion:RemoveOnDeath()
	return true
end

function modifier_fution_treant_explotion:DestroyOnExpire()
	return true
end

function modifier_fution_treant_explotion:OnDestroy()
	if not IsServer() then
		return
	end
	local mult = self:GetParent().ironwood_treant and 3 or 1
	local pcf = ParticleManager:CreateParticle("particles/econ/items/venomancer/veno_2022_immortal_tail/veno_2022_immortal_poison_nova.vpcf", PATTACH_POINT, self:GetParent())
	ParticleManager:SetParticleControl(pcf, 1, Vector(300,1,300))
	ParticleManager:ReleaseParticleIndex(pcf)

	local units = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, 300, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
	for _,unit in pairs(units) do
		unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_fution_treant_explotion_damage", {duration = 5})
		ApplyDamage({
			victim = unit,
			attacker = self:GetParent(),
			damage = self:GetAbility():GetSpecialValueFor("explotion_damage_base") * mult,
			damage_type = DAMAGE_TYPE_MAGICAL,
			damage_flags = DOTA_DAMAGE_FLAG_NONE,
			ability = self:GetAbility()
		})
	end
end

modifier_fution_treant_explotion_damage = class({})
--Classifications template
function modifier_fution_treant_explotion_damage:IsHidden()
	return false
end

function modifier_fution_treant_explotion_damage:IsDebuff()
	return true
end

function modifier_fution_treant_explotion_damage:IsPurgable()
	return false
end

function modifier_fution_treant_explotion_damage:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_fution_treant_explotion_damage:IsStunDebuff()
	return false
end

function modifier_fution_treant_explotion_damage:RemoveOnDeath()
	return true
end

function modifier_fution_treant_explotion_damage:DestroyOnExpire()
	return true
end

function modifier_fution_treant_explotion_damage:OnCreated()
	if not IsServer() then
		return
	end
	self.mult = self:GetCaster().ironwood_treant and 3 or 1
	self.damage = self:GetAbility():GetSpecialValueFor("explotion_damage_pct") / 100 / self:GetDuration()
	self:StartIntervalThink(1)
end

function modifier_fution_treant_explotion_damage:OnIntervalThink()
	ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = self:GetParent():GetMaxHealth() * (self.damage * self.mult),
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = DOTA_DAMAGE_FLAG_NONE,
		ability = self:GetAbility()
	})
end