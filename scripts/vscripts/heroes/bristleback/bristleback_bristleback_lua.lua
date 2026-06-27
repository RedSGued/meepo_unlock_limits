LinkLuaModifier( "modifier_bristleback_bristleback_lua", "heroes/bristleback/bristleback_bristleback_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_bristleback_bristleback_scepter", "heroes/bristleback/bristleback_bristleback_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_bristleback_bristleback_lua_quill_auto", "heroes/bristleback/bristleback_bristleback_lua.lua", LUA_MODIFIER_MOTION_NONE )

bristleback_bristleback_lua = class({})

function bristleback_bristleback_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then return "bristleback_bristleback_30lvl" end
	return "bristleback_bristleback" 
end

function bristleback_bristleback_lua:GetBehavior()
	if self:GetCaster():HasScepter() then
		return DOTA_ABILITY_BEHAVIOR_POINT 
	end
	return DOTA_ABILITY_BEHAVIOR_PASSIVE 
end

function bristleback_bristleback_lua:GetCooldown(iLevel)
	if self:GetCaster():HasScepter() then
		return self:GetSpecialValueFor("activation_cooldown")
	end  
end

function bristleback_bristleback_lua:GetManaCost(iLevel)
	if self:GetCaster():HasScepter() then
		return self:GetSpecialValueFor("activation_manacost")
	end  
end 

function bristleback_bristleback_lua:OnSpellStart()
    self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_3)
    self:GetCaster():EmitSound("Hero_Bristleback.Bristleback.Active")
    local point = self:GetCursorPosition()
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_bristleback_active_conical_quill_spray", {x = point.x, y = point.y, z = point.z})
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_bristleback_bristleback_scepter", {})
end

function bristleback_bristleback_lua:GetIntrinsicModifierName()
	return "modifier_bristleback_bristleback_lua"
end

modifier_bristleback_bristleback_lua = class({})
--Classifications template
function modifier_bristleback_bristleback_lua:IsHidden()
	return true
end

function modifier_bristleback_bristleback_lua:IsDebuff()
	return false
end

function modifier_bristleback_bristleback_lua:IsPurgable()
	return false
end

function modifier_bristleback_bristleback_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_bristleback_bristleback_lua:IsStunDebuff()
	return false
end

function modifier_bristleback_bristleback_lua:RemoveOnDeath()
	return false
end

function modifier_bristleback_bristleback_lua:DestroyOnExpire()
	return false
end

function modifier_bristleback_bristleback_lua:OnCreated()
	self.parent = self:GetParent()
	self.side_damage_reduction = self:GetAbility():GetSpecialValueFor("side_damage_reduction")
	self.back_damage_reduction = self:GetAbility():GetSpecialValueFor("back_damage_reduction")
	self.side_angle = self:GetAbility():GetSpecialValueFor("side_angle")
	self.back_angle = self:GetAbility():GetSpecialValueFor("back_angle")
	self.quill_release_threshold = self:GetAbility():GetSpecialValueFor("quill_release_threshold")
	-- self.goo_radius = self:GetAbility():GetSpecialValueFor("goo_radius")
	self.goo_radius = self:GetAbility():GetLevelSpecialValueNoOverride("goo_radius", self:GetAbility():GetLevel())
	self.calculated_damage = self.calculated_damage or 0
	self.bristleback_quill_spray_lua = self:GetParent():FindAbilityByName("bristleback_quill_spray_lua")
	self.bristleback_viscous_nasal_goo_lua = self:GetParent():FindAbilityByName("bristleback_viscous_nasal_goo_lua")
end

function modifier_bristleback_bristleback_lua:OnRefresh()
	self:OnCreated()
end

function modifier_bristleback_bristleback_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
	}
end

function modifier_bristleback_bristleback_lua:GetModifierIncomingDamage_Percentage(data)
	if data.target:PassivesDisabled() then return 0 end
	if data.target:GetTeamNumber() == data.attacker:GetTeamNumber() then return 0 end
	if data.attacker:IsBuilding() then return 0 end
	local back_direction = VectorToAngles(data.target:GetForwardVector() * -1).y
	local attacker_vector = (data.attacker:GetOrigin() - data.target:GetOrigin())
	local attacker_direction = VectorToAngles( attacker_vector ).y
	local angle_diff = math.abs( AngleDiff( back_direction, attacker_direction ) )
	
	self.calculated_damage = self.calculated_damage + data.damage
	if angle_diff < self.back_angle then
		local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_bristleback/bristleback_back_dmg.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
		ParticleManager:SetParticleControl(particle, 1, self.parent:GetAbsOrigin())
		ParticleManager:SetParticleControlEnt(particle, 1, self.parent, PATTACH_POINT_FOLLOW, "attach_hitloc", self.parent:GetAbsOrigin(), true)
		ParticleManager:ReleaseParticleIndex(particle)
		local particle2 = ParticleManager:CreateParticle("particles/units/heroes/hero_bristleback/bristleback_back_lrg_dmg.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
		ParticleManager:SetParticleControlEnt(particle2, 1, self.parent, PATTACH_POINT_FOLLOW, "attach_hitloc", self.parent:GetAbsOrigin(), true)
		ParticleManager:ReleaseParticleIndex(particle2)
		self.parent:EmitSound("Hero_Bristleback.Bristleback")

		if self.goo_radius > 0 then
			if self.bristleback_viscous_nasal_goo_lua:GetLevel() > 0 then
				if self.calculated_damage >= self.quill_release_threshold then
					local stacks = math.floor(self.calculated_damage/self.quill_release_threshold)
					self.parent:AddNewModifier(self.parent, self.bristleback_viscous_nasal_goo_lua, "modifier_bristleback_bristleback_lua_quill_auto", {stacks = stacks})
					self.calculated_damage = self.calculated_damage % self.quill_release_threshold
				end
			end
		else
			if self.bristleback_quill_spray_lua:GetLevel() > 0 then
				if self.calculated_damage >= self.quill_release_threshold then
					local stacks = math.floor(self.calculated_damage/self.quill_release_threshold)
					self.parent:AddNewModifier(self.parent, self.bristleback_quill_spray_lua, "modifier_bristleback_bristleback_lua_quill_auto", {stacks = stacks})
					self.calculated_damage = self.calculated_damage % self.quill_release_threshold
				end
			end
		end

		if self:GetAbility():bIsUpgraded() then
			self:GetParent():Heal(100, self:GetAbility())
		end
		return self.back_damage_reduction * (-1)

	elseif angle_diff < self.side_angle then
		local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_bristleback/bristleback_back_dmg.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
		ParticleManager:SetParticleControl(particle, 1, self.parent:GetAbsOrigin())
		ParticleManager:SetParticleControlEnt(particle, 1, self.parent, PATTACH_POINT_FOLLOW, "attach_hitloc", self.parent:GetAbsOrigin(), true)
		ParticleManager:ReleaseParticleIndex(particle)

		return self.side_damage_reduction * (-1)
	end
end

modifier_bristleback_bristleback_lua_quill_auto = class({})
--Classifications template
function modifier_bristleback_bristleback_lua_quill_auto:IsHidden()
	return true
end

function modifier_bristleback_bristleback_lua_quill_auto:IsDebuff()
	return false
end

function modifier_bristleback_bristleback_lua_quill_auto:IsPurgable()
	return false
end

function modifier_bristleback_bristleback_lua_quill_auto:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_bristleback_bristleback_lua_quill_auto:IsStunDebuff()
	return false
end

function modifier_bristleback_bristleback_lua_quill_auto:RemoveOnDeath()
	return true
end

function modifier_bristleback_bristleback_lua_quill_auto:DestroyOnExpire()
	return true
end

function modifier_bristleback_bristleback_lua_quill_auto:OnCreated(data)
	if not IsServer() then
		return
	end
	if self:GetAbility():GetAbilityName() == "bristleback_viscous_nasal_goo_lua" then
		self.bristleback_viscous_nasal_goo_lua = true
		self.goo_radius = self:GetAbility():GetSpecialValueFor("goo_radius")
	end
	self:SetStackCount(data.stacks)
	self:OnIntervalThink()
	self:StartIntervalThink(0.1)
end

function modifier_bristleback_bristleback_lua_quill_auto:OnRefresh(data)
	if not IsServer() then
		return
	end
	self:SetStackCount(self:GetStackCount() + data.stacks)
end

function modifier_bristleback_bristleback_lua_quill_auto:OnIntervalThink()
	if self.bristleback_viscous_nasal_goo_lua then
		local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self.goo_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _,unit in pairs(units) do
			self:GetAbility():OnSpellStart(unit, true)
		end
	else
		self:GetAbility():OnSpellStart(true, true)
	end
	self:DecrementStackCount()
	if self:GetStackCount() <= 0 then
		self:Destroy()
	end
end

modifier_bristleback_bristleback_scepter = class({})

function modifier_bristleback_bristleback_scepter:IsHidden() return true end
function modifier_bristleback_bristleback_scepter:IsPurgable() return false end
function modifier_bristleback_bristleback_scepter:OnCreated()
    if not IsServer() then return end 
    self.parent = self:GetParent()
    self.count = 0
    self.max = self:GetAbility():GetSpecialValueFor("activation_num_quill_sprays")
    self.interval = self:GetAbility():GetSpecialValueFor("activation_spray_interval")
    self.quill_spray_ability = self.parent:FindAbilityByName("bristleback_quill_spray_lua")
    self.bristleback_warpath_lua = self.parent:FindAbilityByName("bristleback_warpath_lua")
    self:StartIntervalThink(self:GetAbility():GetSpecialValueFor("activation_delay"))
end 

function modifier_bristleback_bristleback_scepter:OnIntervalThink()
    if not IsServer() then return end 
	self.bristleback_warpath_lua:AddStack()
    if self.quill_spray_ability and self.quill_spray_ability:IsTrained() then
		self.particle = ParticleManager:CreateParticle("particles/units/heroes/hero_bristleback/bristleback_quill_spray_conical.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
  	    self:AddParticle(self.particle, false, false, -1, false, false)
		self:GetCaster():EmitSound("Hero_Bristleback.QuillSpray.Cast")
        self.parent:FadeGesture(ACT_DOTA_CAST_ABILITY_2)
        self.parent:StartGesture(ACT_DOTA_CAST_ABILITY_2)
		local facing_direction = VectorAngles(self:GetParent():GetForwardVector() * -1).y
		local cleave_targets = FindUnitsInRadius(self:GetParent():GetTeamNumber(),self:GetParent():GetAbsOrigin(),nil,700,DOTA_UNIT_TARGET_TEAM_ENEMY,DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,DOTA_UNIT_TARGET_FLAG_NONE,FIND_ANY_ORDER,false)
		for _,target in pairs(cleave_targets) do
			local attacker_vector = (target:GetOrigin() - self:GetParent():GetOrigin())
			local attacker_direction = VectorToAngles( attacker_vector ).y
			local angle_diff = math.abs( AngleDiff( facing_direction, attacker_direction ) )
			if angle_diff < 45 then
				self.quill_spray_ability:ApplyMod(target)
			end
		end
    end
    self.count = self.count + 1
    if self.count >= self.max then 
        self:Destroy()
    end 
    self:StartIntervalThink(self.interval)
end 

function modifier_bristleback_bristleback_scepter:OnDestroy()
    if not IsServer() then return end 
    self.parent:RemoveModifierByName("modifier_bristleback_active_conical_quill_spray")
end 