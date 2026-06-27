LinkLuaModifier( "modifier_witch_doctor_voodoo_restoration_lua", "heroes/witch_doctor/witch_doctor_voodoo_restoration_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_witch_doctor_voodoo_restoration_lua_heal_buff", "heroes/witch_doctor/witch_doctor_voodoo_restoration_lua.lua", LUA_MODIFIER_MOTION_NONE )

witch_doctor_voodoo_restoration_lua = class({})

function witch_doctor_voodoo_restoration_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "witch_doctor_voodoo_restoration_30lvl"
    end
    return "witch_doctor_voodoo_restoration"
end

function witch_doctor_voodoo_restoration_lua:ResetToggleOnRespawn()
	return true
end

function witch_doctor_voodoo_restoration_lua:OnToggle()
	if self:GetToggleState() then
		EmitSoundOn("Hero_WitchDoctor.Voodoo_Restoration", self:GetCaster())
		EmitSoundOn("Hero_WitchDoctor.Voodoo_Restoration.Loop", self:GetCaster())
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_witch_doctor_voodoo_restoration_lua", {})
	else
		EmitSoundOn("Hero_WitchDoctor.Voodoo_Restoration.Off", self:GetCaster())
		StopSoundOn("Hero_WitchDoctor.Voodoo_Restoration.Loop", self:GetCaster())
		self:GetCaster():RemoveModifierByName("modifier_witch_doctor_voodoo_restoration_lua")
	end
end

modifier_witch_doctor_voodoo_restoration_lua = class({})
--Classifications template
function modifier_witch_doctor_voodoo_restoration_lua:IsHidden()
	return false
end

function modifier_witch_doctor_voodoo_restoration_lua:IsDebuff()
	return false
end

function modifier_witch_doctor_voodoo_restoration_lua:IsPurgable()
	return false
end

function modifier_witch_doctor_voodoo_restoration_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_witch_doctor_voodoo_restoration_lua:IsStunDebuff()
	return false
end

function modifier_witch_doctor_voodoo_restoration_lua:RemoveOnDeath()
	return true
end

function modifier_witch_doctor_voodoo_restoration_lua:DestroyOnExpire()
	return true
end

function modifier_witch_doctor_voodoo_restoration_lua:OnCreated()
	if not IsServer() then
		return
	end
	local heal_interval = self:GetAbility():GetSpecialValueFor("heal_interval")
	self.does_heal_all_allies = self:GetAbility():GetSpecialValueFor("does_heal_all_allies") == 1
	self.heal = self:GetAbility():GetSpecialValueFor("heal") * heal_interval
	self.radius = self:GetAbility():GetSpecialValueFor("radius")
	self.mana_per_second = self:GetAbility():GetSpecialValueFor("mana_per_second") * heal_interval
	self.self_only_heal_percentage = self:GetAbility():GetSpecialValueFor("self_only_heal_percentage")
	self.bonus_heal_percent = self:GetAbility():GetSpecialValueFor("bonus_heal_percent")

	self.mainParticle = ParticleManager:CreateParticle("particles/units/heroes/hero_witchdoctor/witchdoctor_voodoo_restoration.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControlEnt(self.mainParticle, 0, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	ParticleManager:SetParticleControl(self.mainParticle, 1, Vector( self.radius, self.radius, self.radius ) )
	ParticleManager:SetParticleControlEnt(self.mainParticle, 2, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_staff", self:GetParent():GetAbsOrigin(), true)
	-- self:AddParticle(mainParticle, false, false, -1, false, false)

	self:StartIntervalThink(heal_interval)
end

function modifier_witch_doctor_voodoo_restoration_lua:OnRefresh()
	if not IsServer() then
		return
	end
	local heal_interval = self:GetAbility():GetSpecialValueFor("heal_interval")
	self.does_heal_all_allies = self:GetAbility():GetSpecialValueFor("does_heal_all_allies") == 1
	self.heal = self:GetAbility():GetSpecialValueFor("heal") * heal_interval
	self.radius = self:GetAbility():GetSpecialValueFor("radius")
	self.mana_per_second = self:GetAbility():GetSpecialValueFor("mana_per_second") * heal_interval
	self.self_only_heal_percentage = self:GetAbility():GetSpecialValueFor("self_only_heal_percentage")
	self.bonus_heal_percent = self:GetAbility():GetSpecialValueFor("bonus_heal_percent")

	if self.mainParticle then
		ParticleManager:DestroyParticle(self.mainParticle, false)
		ParticleManager:ReleaseParticleIndex(self.mainParticle)
	end
	
	self.mainParticle = ParticleManager:CreateParticle("particles/units/heroes/hero_witchdoctor/witchdoctor_voodoo_restoration.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControlEnt(self.mainParticle, 0, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	ParticleManager:SetParticleControl(self.mainParticle, 1, Vector( self.radius, self.radius, self.radius ) )
	ParticleManager:SetParticleControlEnt(self.mainParticle, 2, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_staff", self:GetParent():GetAbsOrigin(), true)
	-- self:AddParticle(mainParticle, false, false, -1, false, false)

end

function modifier_witch_doctor_voodoo_restoration_lua:OnDestroy()
	if not IsServer() then return end

	ParticleManager:DestroyParticle(self.mainParticle, false)
	ParticleManager:ReleaseParticleIndex(self.mainParticle)
end

function modifier_witch_doctor_voodoo_restoration_lua:OnIntervalThink()
	local mod_s = self:GetParent():FindAllModifiersByName("modifier_witch_doctor_voodoo_restoration_lua_heal_buff")
	local real_heal = (self.heal + self:GetParent():GetMaxHealth() * self.bonus_heal_percent / 100) * (#mod_s + 1)
	if self.does_heal_all_allies then
		local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self.radius, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _,unit in pairs(units) do
			unit:Heal(real_heal, self)
			SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, unit, real_heal, nil)
		end
	else
		local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _,unit in pairs(units) do
			ApplyDamage({
				victim = unit,
				attacker = self:GetCaster(),
				damage = real_heal,
				damage_type = DAMAGE_TYPE_MAGICAL,
				damage_flags = DOTA_DAMAGE_FLAG_NONE,
				ability = self:GetAbility()
			})
		end
		self:GetParent():Heal(real_heal * self.self_only_heal_percentage / 100, self)
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, self:GetParent(), real_heal * self.self_only_heal_percentage / 100, nil)
	end
	self:GetCaster():SpendMana(self.mana_per_second, self:GetAbility())
	if self:GetCaster():GetMana() < self.mana_per_second then
		self:GetAbility():ToggleAbility()
	end
end

function modifier_witch_doctor_voodoo_restoration_lua:DeclareFunctions()
	if self:GetAbility():bIsUpgraded() then
		return {
			MODIFIER_EVENT_ON_TAKEDAMAGE
		}
	end
end

function modifier_witch_doctor_voodoo_restoration_lua:CustomOnTakeDamage(data)
	if data.unit == self:GetParent() and data.attacker:IsRealHero() then
		local mod = data.unit:FindModifierByNameAndCaster("modifier_witch_doctor_voodoo_restoration_lua_heal_buff", data.attacker)
		if not mod then
			self:GetParent():AddNewModifier(data.attacker, self:GetAbility(), "modifier_witch_doctor_voodoo_restoration_lua_heal_buff", {duration = 2})
		else
			mod:SetDuration(2, true)
		end
	end
end

modifier_witch_doctor_voodoo_restoration_lua_heal_buff = class({})
--Classifications template
function modifier_witch_doctor_voodoo_restoration_lua_heal_buff:IsHidden()
	return true
end

function modifier_witch_doctor_voodoo_restoration_lua_heal_buff:IsDebuff()
	return false
end

function modifier_witch_doctor_voodoo_restoration_lua_heal_buff:IsPurgable()
	return false
end

function modifier_witch_doctor_voodoo_restoration_lua_heal_buff:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_witch_doctor_voodoo_restoration_lua_heal_buff:IsStunDebuff()
	return false
end

function modifier_witch_doctor_voodoo_restoration_lua_heal_buff:RemoveOnDeath()
	return true
end

function modifier_witch_doctor_voodoo_restoration_lua_heal_buff:DestroyOnExpire()
	return true
end

function modifier_witch_doctor_voodoo_restoration_lua_heal_buff:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end
