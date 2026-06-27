puck_phase_shift_lua = class({})

function puck_phase_shift_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "puck_phase_shift_30lvl"
    end
    return "puck_phase_shift"
end

function puck_phase_shift_lua:OnSpellStart()
	local caster = self:GetCaster()

	local duration = self:GetSpecialValueFor("duration")

	ProjectileManager:ProjectileDodge( self:GetCaster() )

	self.modifier = self:GetCaster():AddNewModifier(self:GetCaster(),self,"modifier_puck_phase_shift_lua",{ duration = duration })

	EmitSoundOn( "Hero_Puck.Phase_Shift", self:GetCaster() )
end

function puck_phase_shift_lua:OnChannelFinish( bInterrupted )
	if not self.modifier:IsNull() then
		self.modifier:Destroy()
	end
	StopSoundOn( "Hero_Puck.Phase_Shift", self:GetCaster() )
end

function puck_phase_shift_lua:OnProjectileHit( target, location )
	if not target then return end
	local mod = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_puck_phase_shift_lua_damage", {})
	self:GetCaster():PerformAttack(target,true,true,true,false,false,false,false)
	mod:Destroy()
end

LinkLuaModifier( "modifier_puck_phase_shift_lua", "heroes/puck/puck_phase_shift_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_puck_phase_shift_lua_damage", "heroes/puck/puck_phase_shift_lua.lua", LUA_MODIFIER_MOTION_NONE )

modifier_puck_phase_shift_lua = class({})

function modifier_puck_phase_shift_lua:IsHidden()
	return false
end

function modifier_puck_phase_shift_lua:IsDebuff()
	return false
end

function modifier_puck_phase_shift_lua:IsPurgable()
	return false
end

function modifier_puck_phase_shift_lua:OnCreated( kv )
	if IsServer() then
        MeepoBossMode:AddedOrdersModifier(self)
		self:GetAbility():EndCooldown()
		self:GetAbility():SetActivated(false)
		self.cooldown = self:GetAbility():bIsUpgraded() and 100 or 0
		self.effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_puck/puck_phase_shift.vpcf", PATTACH_WORLDORIGIN, self:GetParent() )
		ParticleManager:SetParticleControl( self.effect_cast, 0, self:GetParent():GetOrigin() )

		self.projectile_name = self:GetCaster():GetRangedProjectileName()
		self.projectile_speed = self:GetCaster():GetProjectileSpeed()
		if self:GetCaster():HasModifier("modifier_item_aghanims_shard") then
			local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetCaster():Script_GetAttackRange(), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
			for _,unit in pairs(units) do
				local info = {
					Target = unit,
					Source = self:GetParent(),
					Ability = self:GetAbility(),	
					
					EffectName = self.projectile_name,
					iMoveSpeed = self.projectile_speed,
					bDodgeable = true,
				}
				ProjectileManager:CreateTrackingProjectile(info)
			end
		end
	end
	if self:GetAbility():bIsUpgraded() then
		for i=0,5 do
			if self:GetCaster().GetAbilityByIndex then
				local abi = self:GetCaster():GetAbilityByIndex(i)
				if abi then
					abi:SetCooldownSpeed(2)
				end
			end
		end
		for i=0,8 do
			if self:GetCaster().GetItemInSlot then
				local item = self:GetCaster():GetItemInSlot(i)
				if item then
					item:SetCooldownSpeed(2)
				end
			end
		end
	end
end

function modifier_puck_phase_shift_lua:OnDestroy( kv )
	if IsServer() then
		self:GetAbility():SetActivated(true)
		self:GetAbility():StartCooldown(self:GetAbility():GetEffectiveCooldown(self:GetAbility():GetLevel()))

		ParticleManager:DestroyParticle( self.effect_cast, false )
		ParticleManager:ReleaseParticleIndex( self.effect_cast )
		if self:GetAbility():bIsUpgraded() then

			for i=0,5 do
				if self:GetCaster().GetAbilityByIndex then
					local abi = self:GetCaster():GetAbilityByIndex(i)
					if abi then
						abi:SetCooldownSpeed(1)
					end
				end
			end
			for i=0,8 do
				if self:GetCaster().GetItemInSlot then
					local item = self:GetCaster():GetItemInSlot(i)
					if item then
						item:SetCooldownSpeed(1)
					end
				end
			end
		end
	end
end

function modifier_puck_phase_shift_lua:CheckState()
	return {
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_OUT_OF_GAME] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
	}
end

function modifier_puck_phase_shift_lua:OnOrder(data)
	if data.unit == self:GetParent() then
		self:GetParent():InterruptChannel()
	end
end

modifier_puck_phase_shift_lua_damage = class({})
--Classifications template
function modifier_puck_phase_shift_lua_damage:IsHidden()
	return true
end

function modifier_puck_phase_shift_lua_damage:IsDebuff()
	return false
end

function modifier_puck_phase_shift_lua_damage:IsPurgable()
	return false
end

function modifier_puck_phase_shift_lua_damage:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_puck_phase_shift_lua_damage:IsStunDebuff()
	return false
end

function modifier_puck_phase_shift_lua_damage:RemoveOnDeath()
	return false
end

function modifier_puck_phase_shift_lua_damage:DestroyOnExpire()
	return false
end

function modifier_puck_phase_shift_lua_damage:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE
	}
end

function modifier_puck_phase_shift_lua_damage:GetModifierPreAttack_BonusDamage()
	return self:GetAbility():GetSpecialValueFor("shard_bonus_damage")
end