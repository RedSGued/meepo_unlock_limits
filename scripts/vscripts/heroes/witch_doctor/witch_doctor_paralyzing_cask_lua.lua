witch_doctor_paralyzing_cask_lua = class({})

function witch_doctor_paralyzing_cask_lua:OnAbilityUpgrade(hUpgradeAbility)
	if not self.witch_doctor_voodoo_restoration_30lvl and hUpgradeAbility:GetAbilityName() == "witch_doctor_voodoo_restoration" and hUpgradeAbility:bIsUpgraded() then
		self.witch_doctor_voodoo_restoration_30lvl = true
		local abi = self:GetCaster():AddAbility("witch_doctor_voodoo_restoration_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("witch_doctor_voodoo_restoration", "witch_doctor_voodoo_restoration_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), self, "modifier_witch_doctor_voodoo_restoration_30lvl", {})
	end
end

function witch_doctor_paralyzing_cask_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "witch_doctor_paralyzing_cask_30lvl"
    end
    return "witch_doctor_paralyzing_cask"
end

function witch_doctor_paralyzing_cask_lua:OnSpellStart()
	local speed = self:GetSpecialValueFor("speed")

	EmitSoundOn("Hero_WitchDoctor.Paralyzing_Cask_Cast", self:GetCaster())

	ProjectileManager:CreateTrackingProjectile({
		Target = self:GetCursorTarget(),
		Source = self:GetCaster(),
		Ability = self,	
		
		EffectName = "particles/units/heroes/hero_witchdoctor/witchdoctor_cask.vpcf",
		iMoveSpeed = speed,
		bDodgeable = false,
		ExtraData = {
			bounces = 0
		}
	})
end

function witch_doctor_paralyzing_cask_lua:OnProjectileHit_ExtraData(hTarget, vLocation, ExtraData)
	if not hTarget then
		return
	end

	local delay = self:GetSpecialValueFor("bounce_delay")
	local bounce_range = self:GetSpecialValueFor("bounce_range")
	local hero_duration = self:GetSpecialValueFor("hero_duration")
	local bounces = self:GetSpecialValueFor("bounces")
	local speed = self:GetSpecialValueFor("speed")
	local base_damage = self:GetSpecialValueFor("base_damage")
	local bounce_bonus_damage = self:GetSpecialValueFor("bounce_bonus_damage")
	
	ApplyDamage({
		victim = hTarget,
		attacker = self:GetCaster(),
		damage = base_damage + bounce_bonus_damage * ExtraData.bounces,
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = DOTA_DAMAGE_FLAG_NONE,
		ability = self
	})
	
	EmitSoundOn("Hero_WitchDoctor.Paralyzing_Cask_Bounce", hTarget)
	hTarget:AddNewModifier(self:GetCaster(), self, "modifier_stunned", {duration = hero_duration * (1 - hTarget:GetStatusResistance())})
	if ExtraData.bounces >= bounces then
		return
	end

	Timers:CreateTimer(delay,function()
		local target_found = false
		local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), vLocation, nil, bounce_range, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _,unit in pairs(units) do
			if unit ~= hTarget then
				target_found = true

				ProjectileManager:CreateTrackingProjectile({
					Target = unit,
					-- Source = self:GetCaster(),
					Ability = self,	
					vSourceLoc = hTarget:GetAbsOrigin(),
					EffectName = "particles/units/heroes/hero_witchdoctor/witchdoctor_cask.vpcf",
					iMoveSpeed = speed,
					bDodgeable = false,
					ExtraData = {
						bounces = ExtraData.bounces + 1
					}
				})

				break
			end
		end
		if not target_found and self:bIsUpgraded() then
			local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), vLocation, nil, 99999, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST, false)
			if units[2] then
				hTarget:MoveToNPC(units[2])
				hTarget:AddNewModifier(self:GetCaster(), self, "modifier_witch_doctor_paralyzing_cask_fear", {target = units[2]:entindex()})
			end
		end
	end)
end

LinkLuaModifier("modifier_witch_doctor_paralyzing_cask_fear", "heroes/witch_doctor/witch_doctor_paralyzing_cask_lua", LUA_MODIFIER_MOTION_NONE)

modifier_witch_doctor_paralyzing_cask_fear = class({})
--Classifications template
function modifier_witch_doctor_paralyzing_cask_fear:IsHidden()
	return true
end

function modifier_witch_doctor_paralyzing_cask_fear:IsDebuff()
	return true
end

function modifier_witch_doctor_paralyzing_cask_fear:IsPurgable()
	return true
end

function modifier_witch_doctor_paralyzing_cask_fear:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_witch_doctor_paralyzing_cask_fear:IsStunDebuff()
	return true
end

function modifier_witch_doctor_paralyzing_cask_fear:RemoveOnDeath()
	return true
end

function modifier_witch_doctor_paralyzing_cask_fear:DestroyOnExpire()
	return true
end

function modifier_witch_doctor_paralyzing_cask_fear:OnCreated(data)
	if not IsServer() then
		return
	end
	self.target = EntIndexToHScript(data.target)
	self:GetParent():MoveToNPC(self.target)
	self:StartIntervalThink(FrameTime())
end

function modifier_witch_doctor_paralyzing_cask_fear:OnIntervalThink()
	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, 99999, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST, false)
	if units[2] then
		if (units[2]:GetAbsOrigin() - self:GetParent():GetAbsOrigin()):Length2D() <= 1500 then
			self:SetDuration(2, true)
			self:StartIntervalThink(-1)
		end
		self:GetParent():MoveToNPC(units[2])
	else
		self:Destroy()
	end
end

function modifier_witch_doctor_paralyzing_cask_fear:OnDestroy()
	if not IsServer() then
		return
	end
	self:GetParent():Stop()
end

function modifier_witch_doctor_paralyzing_cask_fear:GetEffectName()
	return "particles/units/heroes/hero_lone_druid/lone_druid_savage_roar_debuff.vpcf"
end

function modifier_witch_doctor_paralyzing_cask_fear:GetStatusEffectName()
	return "particles/status_fx/status_effect_lone_druid_savage_roar.vpcf"
end

function modifier_witch_doctor_paralyzing_cask_fear:StatusEffectPriority()
	return 10
end

function modifier_witch_doctor_paralyzing_cask_fear:CheckState()
	return {
		[MODIFIER_STATE_COMMAND_RESTRICTED] = true,
		[MODIFIER_STATE_DISARMED] = true,
		[MODIFIER_STATE_SILENCED] = true,
		[MODIFIER_STATE_PROVIDES_VISION] = true,
		[MODIFIER_STATE_FEARED] = true,
	}
end

LinkLuaModifier("modifier_witch_doctor_voodoo_restoration_30lvl", "heroes/witch_doctor/witch_doctor_paralyzing_cask_lua", LUA_MODIFIER_MOTION_NONE)

modifier_witch_doctor_voodoo_restoration_30lvl = class({})
--Classifications template
function modifier_witch_doctor_voodoo_restoration_30lvl:IsHidden()
	return true
end

function modifier_witch_doctor_voodoo_restoration_30lvl:IsDebuff()
	return false
end

function modifier_witch_doctor_voodoo_restoration_30lvl:IsPurgable()
	return false
end

function modifier_witch_doctor_voodoo_restoration_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_witch_doctor_voodoo_restoration_30lvl:IsStunDebuff()
	return false
end

function modifier_witch_doctor_voodoo_restoration_30lvl:RemoveOnDeath()
	return false
end

function modifier_witch_doctor_voodoo_restoration_30lvl:DestroyOnExpire()
	return false
end

function modifier_witch_doctor_voodoo_restoration_30lvl:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

function modifier_witch_doctor_voodoo_restoration_30lvl:CustomOnTakeDamage(data)
	if data.attacker == self:GetParent() and not data.unit:IsBuilding() and not data.unit:IsOther() then
		if not self:GetAbility():GetToggleState() then return end	
		if data.damage_category == DOTA_DAMAGE_CATEGORY_SPELL  and data.inflictor and not FlagExist(data.damage_flags, DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL) then

			self.lifesteal_pfx = ParticleManager:CreateParticle("particles/items3_fx/octarine_core_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, data.attacker)
			ParticleManager:SetParticleControl(self.lifesteal_pfx, 0, data.attacker:GetAbsOrigin())
			ParticleManager:ReleaseParticleIndex(self.lifesteal_pfx)
			
			data.attacker:HealWithParams(data.damage * (50 / 100), self:GetAbility(), true, true, self:GetParent(), true)
		end
	end
end