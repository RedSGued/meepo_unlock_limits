lina_light_strike_array_lua = class({})

function lina_light_strike_array_lua:OnAbilityUpgrade(hUpgradeAbility)
	if not self.lina_dragon_slave_30lvl and hUpgradeAbility:GetAbilityName() == "lina_dragon_slave" and hUpgradeAbility:bIsUpgraded() then
		self.lina_dragon_slave_30lvl = true
		local abi = self:GetCaster():AddAbility("lina_dragon_slave_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("lina_dragon_slave", "lina_dragon_slave_30lvl", false, true)
	end
	if not self.lina_fiery_soul_30lvl and hUpgradeAbility:GetAbilityName() == "lina_fiery_soul" and hUpgradeAbility:bIsUpgraded() then
		self.lina_fiery_soul_30lvl = true
		local abi = self:GetCaster():AddAbility("lina_fiery_soul_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("lina_fiery_soul", "lina_fiery_soul_30lvl", false, true)
		self:GetCaster():RemoveModifierByName("modifier_lina_fiery_soul_30lvl")
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_lina_fiery_soul_30lvl", {})
	end
	if not self.lina_laguna_blade_30lvl and hUpgradeAbility:GetAbilityName() == "lina_laguna_blade" and hUpgradeAbility:bIsUpgraded() then
		self.lina_laguna_blade_30lvl = true
		local abi = self:GetCaster():AddAbility("lina_laguna_blade_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("lina_laguna_blade", "lina_laguna_blade_30lvl", false, true)
	end
end

function lina_light_strike_array_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "lina_light_strike_array_30lvl"
    end
    return "lina_light_strike_array"
end

function lina_light_strike_array_lua:OnSpellStart()
	CreateModifierThinker(self:GetCaster(), self, "modifier_lina_light_strike_array_lua_thinker", {duration = self:GetSpecialValueFor("light_strike_array_delay_time")}, self:GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
end

function lina_light_strike_array_lua:OnSpellStart_point(point)
	CreateModifierThinker(self:GetCaster(), self, "modifier_lina_light_strike_array_lua_thinker", {duration = self:GetSpecialValueFor("light_strike_array_delay_time"), ignore_damage = true}, point, self:GetCaster():GetTeamNumber(), false)
end

function lina_light_strike_array_lua:GetIntrinsicModifierName()
	return "modifier_lina_light_strike_array_lua"
end

LinkLuaModifier("modifier_lina_light_strike_array_lua", "heroes/lina/lina_light_strike_array_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_lina_light_strike_array_lua_thinker", "heroes/lina/lina_light_strike_array_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_lina_light_strike_array_lua_burn", "heroes/lina/lina_light_strike_array_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_lina_fiery_soul_30lvl", "heroes/lina/lina_light_strike_array_lua", LUA_MODIFIER_MOTION_NONE)

modifier_lina_light_strike_array_lua_thinker = class({})
--Classifications template
function modifier_lina_light_strike_array_lua_thinker:IsHidden()
	return true
end

function modifier_lina_light_strike_array_lua_thinker:IsDebuff()
	return false
end

function modifier_lina_light_strike_array_lua_thinker:IsPurgable()
	return false
end

function modifier_lina_light_strike_array_lua_thinker:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_lina_light_strike_array_lua_thinker:IsStunDebuff()
	return false
end

function modifier_lina_light_strike_array_lua_thinker:RemoveOnDeath()
	return false
end

function modifier_lina_light_strike_array_lua_thinker:DestroyOnExpire()
	return true
end

function modifier_lina_light_strike_array_lua_thinker:OnCreated(data)
	if not IsServer() then
		return
	end
	self.no_damage = data.ignore_damage ~= nil
	self.stun = self:GetAbility():GetSpecialValueFor( "light_strike_array_stun_duration" )
	self.damage = self:GetAbility():GetSpecialValueFor( "light_strike_array_damage" ) * 0.6
	self.radius = self:GetAbility():GetSpecialValueFor( "light_strike_array_aoe" )

	local effect_cast = ParticleManager:CreateParticleForTeam( "particles/units/heroes/hero_lina/lina_spell_light_strike_array_ray_team.vpcf", PATTACH_WORLDORIGIN, self:GetCaster(), self:GetCaster():GetTeamNumber() )
	ParticleManager:SetParticleControl( effect_cast, 0, self:GetParent():GetOrigin() )
	ParticleManager:SetParticleControl( effect_cast, 1, Vector( self.radius, 1, 1 ) )
	ParticleManager:ReleaseParticleIndex( effect_cast )

	EmitSoundOnLocationForAllies( self:GetParent():GetOrigin(), "Ability.PreLightStrikeArray", self:GetCaster() )
end

function modifier_lina_light_strike_array_lua_thinker:OnDestroy()
	if not IsServer() then return end
	GridNav:DestroyTreesAroundPoint( self:GetParent():GetOrigin(), self.radius, false )

	local damageTable = {
		-- victim = target,
		attacker = self:GetCaster(),
		damage = self.damage,
		damage_type = self:GetAbility():GetAbilityDamageType(),
		ability = self, --Optional.
	}
	-- ApplyDamage(damageTable)
	local damage = self:GetAbility():GetSpecialValueFor( "light_strike_array_burn_damage_tooltip" )
	local mod
	local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(),self:GetParent():GetOrigin(),nil,self.radius,DOTA_UNIT_TARGET_TEAM_ENEMY,DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,0,0,false)
	if #enemies > 0 then
		local abi = self:GetCaster():FindAbilityByName("lina_fiery_soul")
		if not abi then
			abi = self:GetCaster():FindAbilityByName("lina_fiery_soul_30lvl")
		end
		if abi and abi:GetLevel() > 0 then
			mod = self:GetCaster():AddNewModifier(self:GetCaster(), abi, "modifier_lina_fiery_soul", {duration = abi:GetSpecialValueFor("fiery_soul_stack_duration")})
		end
	end
	if not self.no_damage then
		for _,enemy in pairs(enemies) do
			damageTable.victim = enemy
			ApplyDamage( damageTable )
			enemy:AddNewModifier(self:GetCaster(),self:GetAbility(),"modifier_stunned",{ duration = self.stun * (1 - enemy:GetStatusResistance()) })
			if damage > 0 then
				enemy:AddNewModifier(self:GetCaster(),self:GetAbility(),"modifier_lina_light_strike_array_lua_burn",{ duration = 3 })
			end
			if mod then
				if mod:GetStackCount() < 7 then
					mod:IncrementStackCount()
				end
			end
		end
	else
		for _,enemy in pairs(enemies) do
			enemy:AddNewModifier(self:GetCaster(),self:GetAbility(),"modifier_stunned",{ duration = self.stun * (1 - enemy:GetStatusResistance()) })
		end
	end

	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_lina/lina_spell_light_strike_array.vpcf", PATTACH_WORLDORIGIN, nil )
	ParticleManager:SetParticleControl( effect_cast, 0, self:GetParent():GetOrigin() )
	ParticleManager:SetParticleControl( effect_cast, 1, Vector( self.radius, 1, 1 ) )
	ParticleManager:ReleaseParticleIndex( effect_cast )

	EmitSoundOnLocationWithCaster( self:GetParent():GetOrigin(), "Ability.LightStrikeArray", self:GetCaster() )

	UTIL_Remove( self:GetParent() )
end

modifier_lina_light_strike_array_lua_burn = class({})
--Classifications template
function modifier_lina_light_strike_array_lua_burn:IsHidden()
	return false
end

function modifier_lina_light_strike_array_lua_burn:IsDebuff()
	return true
end

function modifier_lina_light_strike_array_lua_burn:IsPurgable()
	return true
end

function modifier_lina_light_strike_array_lua_burn:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_lina_light_strike_array_lua_burn:IsStunDebuff()
	return false
end

function modifier_lina_light_strike_array_lua_burn:RemoveOnDeath()
	return true
end

function modifier_lina_light_strike_array_lua_burn:DestroyOnExpire()
	return true
end

function modifier_lina_light_strike_array_lua_burn:OnCreated()
	if not IsServer() then
		return
	end
	self.damage = self:GetAbility():GetSpecialValueFor( "light_strike_array_burn_damage_tooltip" ) / self:GetDuration()
	self:StartIntervalThink(1)
end

function modifier_lina_light_strike_array_lua_burn:OnIntervalThink()
	ApplyDamage({
		victim = self:GetParent(),
		attacker = self:GetCaster(),
		damage = self.damage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = 0,
		ability = self:GetAbility()
	})
end

modifier_lina_light_strike_array_lua = class({})
--Classifications template
function modifier_lina_light_strike_array_lua:IsHidden()
	return true
end

function modifier_lina_light_strike_array_lua:IsDebuff()
	return false
end

function modifier_lina_light_strike_array_lua:IsPurgable()
	return false
end

function modifier_lina_light_strike_array_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_lina_light_strike_array_lua:IsStunDebuff()
	return false
end

function modifier_lina_light_strike_array_lua:RemoveOnDeath()
	return false
end

function modifier_lina_light_strike_array_lua:DestroyOnExpire()
	return false
end

function modifier_lina_light_strike_array_lua:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

function modifier_lina_light_strike_array_lua:CustomOnAttackLanded(data)
	if self:GetParent() == data.attacker then
		if self:GetAbility():bIsUpgraded() then
			self:GetAbility():OnSpellStart_point(self:GetParent():GetOrigin() + RandomVector(RandomInt(300, self:GetParent():Script_GetAttackRange())))
		end
	end
end

modifier_lina_fiery_soul_30lvl = class({})
--Classifications template
function modifier_lina_fiery_soul_30lvl:IsHidden()
	return true
end

function modifier_lina_fiery_soul_30lvl:IsDebuff()
	return false
end

function modifier_lina_fiery_soul_30lvl:IsPurgable()
	return false
end

function modifier_lina_fiery_soul_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_lina_fiery_soul_30lvl:IsStunDebuff()
	return false
end

function modifier_lina_fiery_soul_30lvl:RemoveOnDeath()
	return false
end

function modifier_lina_fiery_soul_30lvl:DestroyOnExpire()
	return false
end

function modifier_lina_fiery_soul_30lvl:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MIN_HEALTH,
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

function modifier_lina_fiery_soul_30lvl:GetMinHealth()
	if self:GetAbility():IsCooldownReady() then
		return 1
	end
	return 0
end

function modifier_lina_fiery_soul_30lvl:CustomOnTakeDamage(data)
	if data.unit == self:GetParent() then
		if self:GetAbility():IsCooldownReady() and self:GetParent():GetHealth() <= 5 then
			self:GetAbility():StartCooldown(self:GetAbility():GetCooldown(self:GetAbility():GetLevel()))
			EmitSoundOn( "Hero_Phoenix.SuperNova.Explode", self:GetParent() )
			local pfx = ParticleManager:CreateParticle( "particles/units/heroes/hero_phoenix/phoenix_supernova_reborn.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
			ParticleManager:SetParticleControl( pfx, 0, self:GetParent():GetAbsOrigin() )
			ParticleManager:SetParticleControl( pfx, 1, Vector(1.5,1.5,1.5) )
			ParticleManager:SetParticleControl( pfx, 3, self:GetParent():GetAbsOrigin() )
			ParticleManager:ReleaseParticleIndex(pfx)

			self:GetParent():SetHealth(self:GetParent():GetMaxHealth() * 0.5)

			local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, 1200,  DOTA_UNIT_TARGET_TEAM_ENEMY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)

			for _,unit in pairs(units) do
				unit:AddNewModifier(self:GetCaster(), self, "modifier_stunned", {duration = 2})
			end
		end
	end
end