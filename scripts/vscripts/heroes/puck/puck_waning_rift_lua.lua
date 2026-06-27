puck_waning_rift_lua = class({})

function puck_waning_rift_lua:GetCooldown()
	if self:bIsUpgraded() then
		return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
	end
	return self:GetSpecialValueFor("AbilityCooldown")
end

function puck_waning_rift_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "puck_waning_rift_30lvl"
	end
	-- не работает для альткаста
	-- if self:GetCaster():GetModifierStackCount("modifier_puck_waning_rift_lua_controll", self:GetCaster()) == 1 then
	-- 	return "puck_waning_rift_secondary"
	-- end
	return "puck_waning_rift"
end

function puck_waning_rift_lua:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

function puck_waning_rift_lua:OnSpellStart()
	local caster = self:GetCaster()

	local radius = self:GetSpecialValueFor("radius")
	local duration = self:GetSpecialValueFor("silence_duration")
	local damage = self:GetSpecialValueFor("damage")
	local max_distance = self:GetSpecialValueFor("max_distance")

	local is_legendary = self:bIsUpgraded()
	local knock_distance = self:GetSpecialValueFor("knock_distance")
	local knock_duration = self:GetSpecialValueFor("knock_duration")

	local target_position = self:GetCursorPosition()
	
	if not caster:IsRooted() then
		FindClearSpaceForUnit(caster, target_position, true)
	end

	local enemies = FindUnitsInRadius(caster:GetTeamNumber(),caster:GetOrigin(),nil,radius,DOTA_UNIT_TARGET_TEAM_ENEMY,DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,0,0,false)

	local damageTable = {
		attacker = caster,
		damage = damage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = self,
		damage_flags = DOTA_DAMAGE_FLAG_NONE,
	}
	for _,enemy in pairs(enemies) do
		damageTable.victim = enemy
		ApplyDamage(damageTable)
		enemy:AddNewModifier(caster,self,"modifier_puck_waning_rift_lua",{ duration = duration * (1 - enemy:GetStatusResistance()) })
		
		if is_legendary and knock_distance > 0 then
			local enemy_direction = (enemy:GetAbsOrigin() - caster:GetAbsOrigin()):Normalized()
			enemy:AddNewModifier(self:GetCaster(), self, "modifier_generic_arc_lua", {
				dir_x = enemy_direction.x,
				dir_y = enemy_direction.y,
				distance = knock_distance,
				duration = knock_duration,
				activity = ACT_DOTA_FLAIL
			})
		end
	end

	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_puck/puck_waning_rift.vpcf", PATTACH_WORLDORIGIN, self:GetCaster() )
	ParticleManager:SetParticleControl( effect_cast, 0, self:GetCaster():GetOrigin() )
	ParticleManager:SetParticleControl( effect_cast, 1, Vector( radius, radius, radius ) )
	ParticleManager:ReleaseParticleIndex( effect_cast )

	EmitSoundOnLocationWithCaster( self:GetCaster():GetOrigin(), "Hero_Puck.Waning_Rift", self:GetCaster() )
end

LinkLuaModifier("modifier_puck_waning_rift_lua", "heroes/puck/puck_waning_rift_lua", LUA_MODIFIER_MOTION_NONE)

modifier_puck_waning_rift_lua = class({})
--Classifications template
function modifier_puck_waning_rift_lua:IsHidden()
	return false
end

function modifier_puck_waning_rift_lua:IsDebuff()
	return true
end

function modifier_puck_waning_rift_lua:IsPurgable()
	return true
end

function modifier_puck_waning_rift_lua:IsPurgeException()
	return true
end

-- Optional Classifications
function modifier_puck_waning_rift_lua:IsStunDebuff()
	return false
end

function modifier_puck_waning_rift_lua:RemoveOnDeath()
	return true
end

function modifier_puck_waning_rift_lua:DestroyOnExpire()
	return true
end

function modifier_puck_waning_rift_lua:OnCreated()
	if not IsServer() then
		return
	end
	self.damage_disabled = self:GetAbility():bIsUpgraded()
end

function modifier_puck_waning_rift_lua:CheckState()
	return {
		[MODIFIER_STATE_SILENCED] = true,
	}
end

function modifier_puck_waning_rift_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE
	}
end

function modifier_puck_waning_rift_lua:GetModifierDamageOutgoing_Percentage(data)
	if not self.damage_disabled then
		return 100
	end
	if data and data.target and data.target == self:GetCaster() then
		return -200
	end
end

function modifier_puck_waning_rift_lua:GetEffectName()
	return "particles/generic_gameplay/generic_silenced.vpcf"
end

function modifier_puck_waning_rift_lua:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end