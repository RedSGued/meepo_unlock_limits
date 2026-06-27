witch_doctor_death_ward_lua = class({})

function witch_doctor_death_ward_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "witch_doctor_death_ward_30lvl"
    end
    return "witch_doctor_death_ward"
end

function witch_doctor_death_ward_lua:GetChannelTime()
	if self:bIsUpgraded() then
		return 0
	end
	return self:GetSpecialValueFor("AbilityChannelTime")
end

function witch_doctor_death_ward_lua:GetBehavior()
	if self:bIsUpgraded() then
		return DOTA_ABILITY_BEHAVIOR_POINT
	end
	return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_CHANNELLED
end

function witch_doctor_death_ward_lua:OnSpellStart()
	self.ward = self:CreateWard(self:GetCursorPosition())
	self:EndCooldown()
	if self:bIsUpgraded() then
		self:SetActivated(false)
	end
	EmitSoundOn("Hero_WitchDoctor.Death_WardBuild", self.ward)
end

function witch_doctor_death_ward_lua:OnChannelFinish(bInterrupted)
	self.ward.mod:OnIntervalThink()
end

function witch_doctor_death_ward_lua:CreateWard(position, reduction, is_switch)
	local unit = CreateUnitByName("npc_dota_witch_doctor_death_ward", position, true, self:GetCaster(), self:GetCaster(), self:GetCaster():GetTeamNumber())
	unit:SetControllableByPlayer(self:GetCaster():GetPlayerID(), true)
	unit:SetOwner(self:GetCaster())
	unit:SetBaseAttackTime( 0.22 )
	unit:SetBaseDamageMin(self:GetSpecialValueFor("damage"))
	unit:SetBaseDamageMax(self:GetSpecialValueFor("damage"))

	unit.mod = unit:AddNewModifier(self:GetCaster(), self, "modifier_witch_doctor_death_ward_lua", {duration = self:GetSpecialValueFor("AbilityChannelTime"), reduction = reduction, is_switch = is_switch})
	return unit
end

function witch_doctor_death_ward_lua:OnProjectileHit_ExtraData(hTarget, vLocation, ExtraData)
	if not hTarget then
		return 
	end
	-- if RollPercentage(hTarget:GetEvasion() * 100) and RollPercentage(self:GetSpecialValueFor("bonus_accuracy")) then
	-- 	return end
	-- end
	local secondary_attack_damage_pct = self:GetSpecialValueFor("secondary_attack_damage_pct")
	if secondary_attack_damage_pct == 0 then
		secondary_attack_damage_pct = 100
	end
	secondary_attack_damage_pct = secondary_attack_damage_pct / 100
	ApplyDamage({
		victim = hTarget,
		attacker = self.ward,
		damage = self:GetSpecialValueFor("damage") * secondary_attack_damage_pct,
		damage_type = DAMAGE_TYPE_PURE,
		damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
		ability = self
	})
	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self.ward:GetAbsOrigin(), nil, self:GetSpecialValueFor("bounce_radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
	for _,unit in pairs(units) do
		if unit ~= hTarget and not ExtraData[tostring(unit:entindex())] then
			ExtraData[tostring(unit:entindex())] = true
			ProjectileManager:CreateTrackingProjectile({
				Target = unit,
				-- Source = self:GetCaster(),
				Ability = self,	
				vSourceLoc = hTarget:GetAbsOrigin(),
				EffectName = "particles/units/heroes/hero_witchdoctor/witchdoctor_ward_attack.vpcf",
				iMoveSpeed = 1000,
				bDodgeable = false,
				ExtraData = ExtraData
			})
			break
		end
	end
end

LinkLuaModifier( "modifier_witch_doctor_death_ward_lua", "heroes/witch_doctor/witch_doctor_death_ward_lua.lua", LUA_MODIFIER_MOTION_NONE )

modifier_witch_doctor_death_ward_lua = class({})
--Classifications template
function modifier_witch_doctor_death_ward_lua:IsHidden()
	return true
end

function modifier_witch_doctor_death_ward_lua:IsDebuff()
	return false
end

function modifier_witch_doctor_death_ward_lua:IsPurgable()
	return false
end

function modifier_witch_doctor_death_ward_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_witch_doctor_death_ward_lua:IsStunDebuff()
	return false
end

function modifier_witch_doctor_death_ward_lua:RemoveOnDeath()
	return true
end

function modifier_witch_doctor_death_ward_lua:DestroyOnExpire()
	return false
end

function modifier_witch_doctor_death_ward_lua:OnCreated(data)
	if not IsServer() then
		return
	end
	self.reduction = data.reduction
	self.is_switch = data.is_switch
	self.hit_tbl = {}
	self.secondary_attack_damage_pct = self:GetAbility():GetSpecialValueFor("secondary_attack_damage_pct")
	if self.secondary_attack_damage_pct == 0 then
		self.secondary_attack_damage_pct = 100
	end
	self.secondary_attack_damage_pct = self.secondary_attack_damage_pct / 100
	self.initial_target_count = self:GetAbility():GetSpecialValueFor("initial_target_count")
	self.wardParticle = ParticleManager:CreateParticle("particles/units/heroes/hero_witchdoctor/witchdoctor_ward_skull.vpcf", PATTACH_POINT_FOLLOW, self:GetParent()) 
	ParticleManager:SetParticleControlEnt(self.wardParticle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetParent():GetAbsOrigin(), true)
	ParticleManager:SetParticleControl(self.wardParticle, 2, self:GetParent():GetAbsOrigin())
	self:StartIntervalThink(self:GetDuration())
end

function modifier_witch_doctor_death_ward_lua:OnIntervalThink()
	if not IsServer() then
		return
	end
	self.stun = true
	StopSoundOn("Hero_WitchDoctor.Death_WardBuild", self:GetParent())
	if not self.is_switch then
		self:GetAbility():SetActivated(true)
		self:GetAbility():UseResources(false, false, false, true)
	end
	self:GetParent():AddNoDraw()
	local parent = self:GetParent()
	Timers:CreateTimer(5,function()
		UTIL_Remove(parent)
	end)
	self:StartIntervalThink(-1)
end

function modifier_witch_doctor_death_ward_lua:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

function modifier_witch_doctor_death_ward_lua:GetModifierDamageOutgoing_Percentage()
	if not IsServer() then
		return
	end
	return -200
end

function modifier_witch_doctor_death_ward_lua:GetModifierAttackRangeBonus()
	return self:GetAbility():GetSpecialValueFor("bonus_attack_range")
end

function modifier_witch_doctor_death_ward_lua:GetModifierAttackSpeedBonus_Constant()
	return self.reduction
end

function modifier_witch_doctor_death_ward_lua:CustomOnAttack(data)
	if data.attacker == self:GetParent() and not data.no_attack_cooldown then
		if self.initial_target_count == 2 then
			local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self:GetParent():Script_GetAttackRange(), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
			for _,unit in pairs(units) do
				if unit ~= data.target then
					self:GetParent():PerformAttack(unit, true, true, true, false, true, false, false)
					break
				end
			end
		end
	end
end

function modifier_witch_doctor_death_ward_lua:CustomOnAttackLanded(data)
	if data.attacker == self:GetParent() then
		ApplyDamage({
			victim = data.target,
			attacker = data.attacker,
			damage = self:GetParent():GetBaseDamageMax() * self.secondary_attack_damage_pct,
			damage_type = DAMAGE_TYPE_PURE,
			damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
			ability = self:GetAbility()
		})
		if self:GetCaster():HasScepter() then
			local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), data.target:GetAbsOrigin(), nil, self:GetAbility():GetSpecialValueFor("bounce_radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
			for _,unit in pairs(units) do
				if unit ~= data.target then
					ProjectileManager:CreateTrackingProjectile({
						Target = unit,
						-- Source = data.target,
						Ability = self:GetAbility(),	
						vSourceLoc = data.target:GetAttachmentOrigin(data.target:ScriptLookupAttachment("attach_hitloc")),
						EffectName = "particles/units/heroes/hero_witchdoctor/witchdoctor_ward_attack.vpcf",
						iMoveSpeed = 1000,
						bDodgeable = false,
						ExtraData = {
							[tostring(data.target:entindex())] = true,
						}
					})
					break
				end
			end
		end
	end
end

function modifier_witch_doctor_death_ward_lua:CheckState()
	return {
		[MODIFIER_STATE_STUNNED] = self.stun,
		[MODIFIER_STATE_UNSELECTABLE] = self.stun,
		[MODIFIER_STATE_CANNOT_MISS] = RandomInt(1, 2) == 1,
		[MODIFIER_STATE_ATTACK_IMMUNE] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_INVULNERABLE] = true
	}
end