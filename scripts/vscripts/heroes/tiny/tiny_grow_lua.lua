LinkLuaModifier( "modifier_tiny_grow_lua", "heroes/tiny/tiny_grow_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_tiny_grow_lua_moving", "heroes/tiny/tiny_grow_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_tiny_prestige_check", "heroes/tiny/tiny_grow_lua.lua", LUA_MODIFIER_MOTION_NONE )

tiny_grow_lua = tiny_grow_lua or class({})

function tiny_grow_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "tiny_grow_30lvl"
	end
    if self:GetCaster():HasModifier("modifier_tiny_prestige_check") then
        return "tiny/ti9_immortal/tiny_grow_prestige"
    end
    return "tiny_grow"
end

function tiny_grow_lua:Spawn()
	if not IsServer() then
		return
	end
	Timers:CreateTimer(0.1,function()
		self.death = "particles/units/heroes/hero_tiny/tiny01_death.vpcf"
		self:GetCaster().tree_linear_effect = "particles/units/heroes/hero_tiny/tiny_tree_linear_proj.vpcf"
		self:GetCaster().tree_tracking_effect = "particles/units/heroes/hero_tiny/tiny_tree_proj.vpcf"
		if string.find( self:GetCaster():GetModelName(), "prestige") then
			self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_tiny_prestige_check", {})
			self.death = "particles/econ/items/tiny/tiny_prestige/tiny_prestige_lvl1_death.vpcf"
			self:GetCaster().tree_linear_effect = "particles/econ/items/tiny/tiny_prestige/tiny_prestige_tree_linear_proj.vpcf"
			self:GetCaster().tree_tracking_effect = "particles/econ/items/tiny/tiny_prestige/tiny_prestige_tree_proj.vpcf"
		end
		self.model_original = self:GetCaster():GetModelName()
	end)
end

function tiny_grow_lua:GetIntrinsicModifierName()
	return "modifier_tiny_grow_lua"
end

function tiny_grow_lua:OnUpgrade()
	local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_tiny/tiny_transform_lvl"..math.min(self:GetLevel()+1, 4)..".vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
	ParticleManager:ReleaseParticleIndex(pcf)
	EmitSoundOn("Tiny.Grow", self:GetCaster())

	if self:bIsUpgraded() then
		Timers:CreateTimer(0.03,function()
			if not self:GetCaster():IsAlive() then
				return FrameTime()
			end
			self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_tiny_grow_lua_moving", {})
		end)
	end
end

function tiny_grow_lua:OnOwnerDied()

	local pfx_name = string.gsub(self.death, "lvl1", "lvl"..math.max(self:GetLevel(),1))

	local death_pfx = ParticleManager:CreateParticle(pfx_name, PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(death_pfx, 0, self:GetCaster():GetAbsOrigin())
	ParticleManager:SetParticleControlForward(death_pfx, 0, self:GetCaster():GetForwardVector())
	ParticleManager:ReleaseParticleIndex(death_pfx)

	EmitSoundOn(string.gsub("Hero_Tiny.Death_01", "01", "0"..math.min(self:GetLevel(), 4)), self:GetCaster())
end

modifier_tiny_grow_lua = class({})
--Classifications template
function modifier_tiny_grow_lua:IsHidden()
	return self:GetStackCount() == 0
end

function modifier_tiny_grow_lua:IsDebuff()
	return false
end

function modifier_tiny_grow_lua:IsPurgable()
	return false
end

function modifier_tiny_grow_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_tiny_grow_lua:IsStunDebuff()
	return false
end

function modifier_tiny_grow_lua:RemoveOnDeath()
	return false
end

function modifier_tiny_grow_lua:DestroyOnExpire()
	return true
end

function modifier_tiny_grow_lua:OnCreated()
	self.bonus_armor = self:GetAbility():GetSpecialValueFor("bonus_armor")
	self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.attack_speed_reduction = self:GetAbility():GetSpecialValueFor("attack_speed_reduction")
	self.move_speed = self:GetAbility():GetSpecialValueFor("move_speed")
	self.caster = self:GetCaster()
	if not IsServer() then
		return
	end
	self.model = self:GetParent():GetModelName()
	self:SetHasCustomTransmitterData( true )
    local model_level = math.min(self:GetAbility():GetLevel() + 1, 4)
	local original_model = self:GetAbility().model_original
	if string.find(original_model, "ancient_tresure_keeper_tiny") then
		if model_level == 2 then
			self.model = "models/items/tiny/ancient_tresure_keeper_small/ancient_tresure_keeper_small.vmdl"
		elseif model_level == 3 then
			self.model = "models/items/tiny/ancient_tresure_keeper_medium/ancient_tresure_keeper_medium.vmdl"
		elseif model_level == 4 then
			self.model = "models/items/tiny/ancient_tresure_keeper_large/ancient_tresure_keeper_large.vmdl"
		end
	elseif string.find(original_model, "scarlet_quarry") then
		if model_level ~= 1 then
			self.model = string.gsub(original_model, "scarlet_quarry01", "scarlet_quarry_0" .. model_level)
		end
	elseif string.find(original_model, "tiny_anthozoa_giant") then
		if model_level == 2 then
			self.model = "models/items/tiny/tiny_anthozoa_giant_belt/tiny_anthozoa_giant_belt.vmdl"
		elseif model_level == 3 then
			self.model = "models/items/tiny/tiny_anthozoa_giant_neck/tiny_anthozoa_giant_neck.vmdl"
		elseif model_level == 4 then
			self.model = "models/items/tiny/tiny_anthozoa_giant_back/tiny_anthozoa_giant_back.vmdl"
		end
	elseif string.find(original_model, "tiny_astral_order") then
		if model_level == 2 then
			self.model = "models/items/tiny/tiny_astral_order_belt/tiny_astral_order_belt.vmdl"
		elseif model_level == 3 then
			self.model = "models/items/tiny/tiny_astral_order_neck/tiny_astral_order_neck.vmdl"
		elseif model_level == 4 then
			self.model = "models/items/tiny/tiny_astral_order_back/tiny_astral_order_back.vmdl"
		end
	elseif string.find(original_model, "tiny_bad_to_the_bone") then
		if model_level == 2 then
			self.model = "models/items/tiny/tiny_bad_to_the_bone_belt/tiny_bad_to_the_bone_belt.vmdl"
		elseif model_level == 3 then
			self.model = "models/items/tiny/tiny_bad_to_the_bone_neck/tiny_bad_to_the_bone_neck.vmdl"
		elseif model_level == 4 then
			self.model = "models/items/tiny/tiny_bad_to_the_bone_back/tiny_bad_to_the_bone_back.vmdl"
		end
	else
		self.model = string.gsub(original_model, "01", "0" .. model_level)
	end
	self:SendBuffRefreshToClients()
end

function modifier_tiny_grow_lua:OnRefresh()
	self:OnCreated()
end

function modifier_tiny_grow_lua:AddCustomTransmitterData()
	return {
		model = self.model,
	}
end

function modifier_tiny_grow_lua:HandleCustomTransmitterData( data )
	self.model = data.model
end
-- 
function modifier_tiny_grow_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_PERCENTAGE,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MODEL_CHANGE
	}
end

function modifier_tiny_grow_lua:GetModifierPhysicalArmorBonus()
	return self.bonus_armor
end

function modifier_tiny_grow_lua:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_tiny_grow_lua:GetModifierAttackSpeedPercentage()
	return self.attack_speed_reduction
end

function modifier_tiny_grow_lua:GetModifierModelChange()
	return self.model
end

function modifier_tiny_grow_lua:GetModifierMoveSpeedBonus_Constant()
	return self.move_speed
end

modifier_tiny_prestige_check = class({})
--Classifications template
function modifier_tiny_prestige_check:IsHidden()
	return true
end

function modifier_tiny_prestige_check:IsDebuff()
	return false
end

function modifier_tiny_prestige_check:IsPurgable()
	return false
end

function modifier_tiny_prestige_check:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_tiny_prestige_check:IsStunDebuff()
	return false
end

function modifier_tiny_prestige_check:RemoveOnDeath()
	return false
end

function modifier_tiny_prestige_check:DestroyOnExpire()
	return false
end

modifier_tiny_grow_lua_moving = class({})
--Classifications template
function modifier_tiny_grow_lua_moving:IsHidden()
	return true
end

function modifier_tiny_grow_lua_moving:IsDebuff()
	return false
end

function modifier_tiny_grow_lua_moving:IsPurgable()
	return false
end

function modifier_tiny_grow_lua_moving:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_tiny_grow_lua_moving:IsStunDebuff()
	return false
end

function modifier_tiny_grow_lua_moving:RemoveOnDeath()
	return false
end

function modifier_tiny_grow_lua_moving:DestroyOnExpire()
	return false
end

function modifier_tiny_grow_lua_moving:CheckState()
	return {
		[MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true
	}
end