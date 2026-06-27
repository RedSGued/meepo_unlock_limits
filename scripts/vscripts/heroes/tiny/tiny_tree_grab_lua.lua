LinkLuaModifier( "modifier_tiny_tree_grab_lua", "heroes/tiny/tiny_tree_grab_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_tiny_tree_grab_lua_30lvl", "heroes/tiny/tiny_tree_grab_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_tiny_tree_grab_lua_30lvl_checker", "heroes/tiny/tiny_tree_grab_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_tiny_tree_grab_lua_tree", "heroes/tiny/tiny_tree_grab_lua.lua", LUA_MODIFIER_MOTION_NONE )

tiny_toss_tree_lua = class({})

function tiny_toss_tree_lua:GetAbilityTextureName()
    if self:GetCaster():HasModifier("modifier_tiny_prestige_check") then
        return "tiny/ti9_immortal/tiny_toss_tree_immortal"
    end
    return "tiny_toss_tree"
end

function tiny_toss_tree_lua:Precache(context)
	PrecacheResource( "particle", "particles/units/heroes/hero_tiny/tiny_tree_grab.vpcf", context )
	PrecacheModel("models/items/tiny/tiny_prestige/tiny_prestige_sword.vmdl", context)
	PrecacheModel("models/items/tiny/ancient_tresure_keeper_palm/ancient_tresure_keeper_palm.vmdl", context)
	PrecacheModel("models/items/tiny/burning_stone_giant_club/burning_stone_giant_club.vmdl", context)
	PrecacheModel("models/items/tiny/frozen_stonehenge/frozen_stonehenge_weapon_frostivus.vmdl", context)
	PrecacheModel("models/items/tiny/scarletquarry_weapon/scarletquarry_weapon.vmdl", context)
	PrecacheModel("models/items/tiny/tiny_anthozoa_giant_weapon/tiny_anthozoa_giant_weapon.vmdl", context)
	PrecacheModel("models/items/tiny/tiny_astral_order_weapon/tiny_astral_order_weapon.vmdl", context)
	PrecacheModel("models/items/tiny/tiny_bad_to_the_bone_weapon/tiny_bad_to_the_bone_weapon.vmdl", context)
end

function tiny_toss_tree_lua:OnSpellStart()
	local target = self:GetCursorTarget()
	if target == nil then 
		velocity = (self:GetCursorPosition() - self:GetCaster():GetAbsOrigin()):Normalized() * self:GetSpecialValueFor("speed")
		local projectile =  
		{
			EffectName 			= self:GetCaster().tree_linear_effect,
			Ability 			= self,
			vSpawnOrigin 		= self:GetCaster():GetOrigin(),
			fDistance 			= self:GetSpecialValueFor("range"),
			fStartRadius 		= self:GetSpecialValueFor("splash_radius"),
			fEndRadius 			= self:GetSpecialValueFor("splash_radius"),
			Source 				= self:GetCaster(),
			bHasFrontalCone 	= true,
			bReplaceExisting 	= false,
			bProvidesVision 	= true,
			iVisionTeamNumber 	= self:GetCaster():GetTeam(),
			iVisionRadius 		= self:GetSpecialValueFor("splash_radius"),
			bDrawsOnMinimap 	= false,
			bVisibleToEnemies 	= true, 
			bDeleteOnHit		= true,
			iUnitTargetTeam 	= DOTA_UNIT_TARGET_TEAM_ENEMY,
			iUnitTargetFlags 	= DOTA_UNIT_TARGET_FLAG_NONE,
			iUnitTargetType 	= DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
			vVelocity 			= Vector(velocity.x,velocity.y,0),
			fExpireTime 		= GameRules:GetGameTime() + 10,
			ExtraData 			= 
			{
				splash_radius 	= self:GetSpecialValueFor("splash_radius")
			}
		}				

		ProjectileManager:CreateLinearProjectile(projectile)
	else
		distance = (target:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Length2D()
		local projectile =  
		{
			EffectName 			= self:GetCaster().tree_tracking_effect,
			Ability 			= self,
			fDistance 			= distance,
			fStartRadius 		= self:GetSpecialValueFor("splash_radius"),
			fEndRadius 			= self:GetSpecialValueFor("splash_radius"),
			Source 				= self:GetCaster(),
			Target 				= target,
			iMoveSpeed 			= self:GetSpecialValueFor("speed"),
			bHasFrontalCone 	= true,
			bReplaceExisting 	= false,
			bProvidesVision 	= true,
			iVisionTeamNumber 	= self:GetCaster():GetTeam(),
			iVisionRadius 		= self:GetSpecialValueFor("splash_radius"),
			bDrawsOnMinimap 	= false,
			bVisibleToEnemies 	= true, 
			bDeleteOnHit		= true,
			bDodgeable 			= true,
			fExpireTime 		= GameRules:GetGameTime() + 10,
			ExtraData 			= 
			{
				splash_radius 	= self:GetSpecialValueFor("splash_radius")
			}
		}				
		ProjectileManager:CreateTrackingProjectile(projectile)
	end
	if string.find( self:GetCaster():GetModelName(), "prestige") then
		EmitSoundOn("Hero_Tiny.Prestige.Throw", self:GetCaster())
		self.sound = "Hero_Tiny.Prestige.Target"
	else
		EmitSoundOn("Hero_Tiny.Tree.Throw", self:GetCaster())
		self.sound = "Hero_Tiny.Tree.Target"
	end
	self:GetCaster():RemoveModifierByName("modifier_tiny_tree_grab_lua_tree")
end

function tiny_toss_tree_lua:OnProjectileHit( target, location )
	if not target then
		EmitSoundOnLocationWithCaster(location, self.sound, self:GetCaster())
		return nil
	end
	EmitSoundOnLocationWithCaster(location, self.sound, self:GetCaster())
    local base_damage = self:GetCaster():GetBaseDamageMax() + self:GetSpecialValueFor("bonus_damage")
    local cleave_targets = FindUnitsInRadius(self:GetCaster():GetTeamNumber(),target:GetAbsOrigin(),nil,self:GetSpecialValueFor("splash_radius"),DOTA_UNIT_TARGET_TEAM_ENEMY,DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,DOTA_UNIT_TARGET_FLAG_NONE,FIND_ANY_ORDER,false)
	for _,unit in pairs(cleave_targets) do
		if unit ~= target then
			ApplyDamage({
				victim = unit,
				attacker = self:GetCaster(),
				damage = base_damage,
				damage_type = DAMAGE_TYPE_PHYSICAL,
				damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
			})
		end
	end
	local cleave_p = ParticleManager:CreateParticle("particles/units/heroes/hero_tiny/tiny_craggy_cleave.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
	ParticleManager:SetParticleControl(cleave_p, 0, target:GetAbsOrigin())
	ParticleManager:SetParticleControl(cleave_p, 1, target:GetAbsOrigin())
	ParticleManager:ReleaseParticleIndex(cleave_p)
	
	local total_damage = self:GetCaster():GetBaseDamageMax() + self:GetSpecialValueFor("bonus_damage")
	ApplyDamage({
		victim = target,
		attacker = self:GetCaster(),
		damage = total_damage,
		damage_type = DAMAGE_TYPE_PHYSICAL,
		damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
	})
	return true
end

tiny_tree_grab_lua = class({})

function tiny_tree_grab_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "tiny_tree_grab_30lvl"
	end
    if self:GetCaster():HasModifier("modifier_tiny_prestige_check") then
        return "tiny/ti9_immortal/tiny_tree_grab_immortal"
    end
    return "tiny_tree_grab"
end

function tiny_tree_grab_lua:Spawn()
	if not IsServer() then
		return
	end
	Timers:CreateTimer(0.1,function()
		if not self.tree then
			local model = "models/heroes/tiny/tiny_tree/tiny_tree.vmdl"
			if string.find( self:GetCaster():GetModelName(), "prestige") then
				model = "models/items/tiny/tiny_prestige/tiny_prestige_sword.vmdl"
			end
			if string.find( self:GetCaster():GetModelName(), "ancient") then
				model = "models/items/tiny/ancient_tresure_keeper_palm/ancient_tresure_keeper_palm.vmdl"
			end
			if string.find( self:GetCaster():GetModelName(), "burning") then
				model = "models/items/tiny/burning_stone_giant_club/burning_stone_giant_club.vmdl"
			end
			if string.find( self:GetCaster():GetModelName(), "frozen") then
				model = "models/items/tiny/frozen_stonehenge/frozen_stonehenge_weapon_frostivus.vmdl"
			end
			if string.find( self:GetCaster():GetModelName(), "scarletquarry") then
				model = "models/items/tiny/scarletquarry_weapon/scarletquarry_weapon.vmdl"
			end
			if string.find( self:GetCaster():GetModelName(), "anthozoa") then
				model = "models/items/tiny/tiny_anthozoa_giant_weapon/tiny_anthozoa_giant_weapon.vmdl"
			end
			if string.find( self:GetCaster():GetModelName(), "astral") then
				model = "models/items/tiny/tiny_astral_order_weapon/tiny_astral_order_weapon.vmdl"
			end
			if string.find( self:GetCaster():GetModelName(), "bone") then
				model = "models/items/tiny/tiny_bad_to_the_bone_weapon/tiny_bad_to_the_bone_weapon.vmdl"
			end
			self.tree = SpawnEntityFromTableSynchronous("prop_dynamic", {model = model})
			self.tree:SetContextThink("HideTree", function(unit)
				if self.tree.ShouldHidden then
					self.tree:RemoveEffects(EF_NODRAW)
				else
					self.tree:AddEffects(EF_NODRAW)
				end
				return FrameTime()
			end, FrameTime())
			self.tree:FollowEntity(self:GetCaster(), true)
			-- self.tree:FollowEntityMerge(self:GetCaster(), "Tree_1")
			self.tree:AddEffects(EF_NODRAW)
		end
	end)
end

function tiny_tree_grab_lua:OnUpgrade()
	local abi = self:GetCaster():FindAbilityByName("tiny_toss_tree_lua")
	if abi then
		abi:SetLevel(self:GetLevel())
	end
end

function tiny_tree_grab_lua:OnSpellStart()
	local target = self:GetCursorTarget()
	if target and target.CutDown then
		target:CutDown(self:GetCaster():GetTeamNumber())
	else
        GridNav:DestroyTreesAroundPoint(target:GetAbsOrigin(), 10, true)
	end
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_tiny_tree_grab_lua_tree", {})
	if self:bIsUpgraded() then
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_tiny_tree_grab_lua_30lvl", {duration = 180})
	end
	self:GetCaster():SwapAbilities("tiny_tree_grab_lua", "tiny_toss_tree_lua", false, true)
	if string.find( self:GetCaster():GetModelName(), "prestige") then
		EmitSoundOn("Hero_Tiny.Prestige.Grab", self:GetCaster())
	else
		EmitSoundOn("Hero_Tiny.Tree.Grab", self:GetCaster())
	end
end

modifier_tiny_tree_grab_lua_tree = class({})
--Classifications template
function modifier_tiny_tree_grab_lua_tree:IsHidden()
	return false
end

function modifier_tiny_tree_grab_lua_tree:IsDebuff()
	return false
end

function modifier_tiny_tree_grab_lua_tree:IsPurgable()
	return false
end

function modifier_tiny_tree_grab_lua_tree:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_tiny_tree_grab_lua_tree:IsStunDebuff()
	return false
end

function modifier_tiny_tree_grab_lua_tree:RemoveOnDeath()
	return true
end

function modifier_tiny_tree_grab_lua_tree:DestroyOnExpire()
	return true
end

function modifier_tiny_tree_grab_lua_tree:OnStackCountChanged()
	if self:GetStackCount() == 0 and self.attack_count ~= 0 then
		self:Destroy()
	end
end

function modifier_tiny_tree_grab_lua_tree:OnCreated()
	self.bonus_damage_buildings = self:GetAbility():GetSpecialValueFor("bonus_damage_buildings")
	self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.splash_range = self:GetAbility():GetSpecialValueFor("splash_range")
	self.splash_pct = self:GetAbility():GetSpecialValueFor("splash_pct")
	self.attack_count = self:GetAbility():GetSpecialValueFor("attack_count")
	self.attack_range = self:GetAbility():GetSpecialValueFor("attack_range") - 150
	self.tiny_avalanche_lua = self:GetCaster():FindAbilityByName("tiny_avalanche_lua")
	if not IsServer() then
		return
	end
	local mod = self:GetCaster():FindModifierByName("modifier_tiny_tree_grab_lua_30lvl")
	if mod then
		self.splash_range = self.splash_range + mod:GetStackCount() * 200
	end
	self:GetAbility().tree.ShouldHidden = true
	self:GetAbility().tree:RemoveEffects(EF_NODRAW)
	self:SetStackCount(self.attack_count)
	self.effect = "particles/units/heroes/hero_tiny/tiny_tree_grab.vpcf"
	self.sound = "Hero_Tiny_Tree.Attack"
	if string.find( self:GetCaster():GetModelName(), "prestige") then
		self.effect = "particles/econ/items/tiny/tiny_prestige/tiny_prestige_tree_melee_hit.vpcf"
		self.sound = "Hero_Tiny_Prestige.Attack"
	end
	self:StartIntervalThink(1)
	self:SetHasCustomTransmitterData(true)
	self:SendBuffRefreshToClients()
end

function modifier_tiny_tree_grab_lua_tree:OnIntervalThink()
	self:SendBuffRefreshToClients()
end

function modifier_tiny_tree_grab_lua_tree:OnDestroy()
	if not IsServer() then
		return
	end
	self:GetCaster():SwapAbilities("tiny_tree_grab_lua", "tiny_toss_tree_lua", true, false)
	local abi = self:GetCaster():FindAbilityByName("tiny_tree_grab_lua")
	if abi then
		abi:UseResources(false, false, false, true)
	end
	self:GetAbility().tree.ShouldHidden = false
	self:GetAbility().tree:AddEffects(EF_NODRAW)
end

function modifier_tiny_tree_grab_lua_tree:AddCustomTransmitterData()
	return {
		effect = self.effect,
		sound = self.sound,
	}
end

function modifier_tiny_tree_grab_lua_tree:HandleCustomTransmitterData( data )
	self.effect = data.effect
	self.sound = data.sound
end

function modifier_tiny_tree_grab_lua_tree:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
		MODIFIER_PROPERTY_TRANSLATE_ATTACK_SOUND,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
		MODIFIER_PROPERTY_BASEATTACK_BONUSDAMAGE,

		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE
	}
end

function modifier_tiny_tree_grab_lua_tree:CustomOnAttackLanded(data)
	if data.attacker == self:GetParent() then
		if ( not self:GetParent():IsIllusion() ) and not self:GetParent():IsRangedAttacker() then
			if data.target ~= nil and data.target:GetTeamNumber() ~= self:GetParent():GetTeamNumber() then
				local direction = data.target:GetOrigin()-self:GetParent():GetOrigin()
				direction.z = 0
				direction = direction:Normalized()
				local facing_direction = data.attacker:GetAnglesAsVector().y
				local cleave_targets = FindUnitsInRadius(data.attacker:GetTeamNumber(),data.attacker:GetAbsOrigin(),nil,self.splash_range,DOTA_UNIT_TARGET_TEAM_ENEMY,DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,DOTA_UNIT_TARGET_FLAG_NONE,FIND_ANY_ORDER,false)
				for _,target in pairs(cleave_targets) do
					if target ~= data.target then
						local attacker_vector = (target:GetOrigin() - data.attacker:GetOrigin())
						local attacker_direction = VectorToAngles( attacker_vector ).y
						local angle_diff = math.abs( AngleDiff( facing_direction, attacker_direction ) )
						if angle_diff < 45 then
							ApplyDamage({
								victim = target,
								attacker = data.attacker,
								damage = data.damage * (self.splash_pct/100),
								damage_type = DAMAGE_TYPE_PHYSICAL,
								damage_flags = DOTA_DAMAGE_FLAG_IGNORES_PHYSICAL_ARMOR + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL,
								ability = self:GetAbility()
							})
						end
					end
				end
				if not (self.attack_count == 0) then
					self:DecrementStackCount()
				end
				local nfx = ParticleManager:CreateParticle("particles/units/heroes/hero_tiny/tiny_tree_grab.vpcf", PATTACH_POINT, self:GetCaster())
				ParticleManager:SetParticleControl(nfx, 0, data.target:GetAbsOrigin())
				ParticleManager:SetParticleControl(nfx, 1, data.target:GetAbsOrigin())
				ParticleManager:SetParticleControlForward(nfx, 2, self:GetCaster():GetForwardVector())
				ParticleManager:ReleaseParticleIndex(nfx)
				-- EmitSoundOn(self.sound, self:GetCaster())
			end
		end
	end
end

function modifier_tiny_tree_grab_lua_tree:GetActivityTranslationModifiers()
	return "tree"
end

function modifier_tiny_tree_grab_lua_tree:GetAttackSound()
	return "Hero_Tiny_Tree.Attack"-- not working?
end

function modifier_tiny_tree_grab_lua_tree:GetModifierAttackRangeBonus()
	return self.attack_range
end

function modifier_tiny_tree_grab_lua_tree:GetModifierBaseAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_tiny_tree_grab_lua_tree:GetModifierDamageOutgoing_Percentage(data)
	if data and data.target and data.target:IsBuilding() then
		return self.bonus_damage_buildings
	end
end

modifier_tiny_tree_grab_lua_30lvl = class({})
--Classifications template
function modifier_tiny_tree_grab_lua_30lvl:IsHidden()
	return false
end

function modifier_tiny_tree_grab_lua_30lvl:IsDebuff()
	return false
end

function modifier_tiny_tree_grab_lua_30lvl:IsPurgable()
	return false
end

function modifier_tiny_tree_grab_lua_30lvl:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_tiny_tree_grab_lua_30lvl:IsStunDebuff()
	return false
end

function modifier_tiny_tree_grab_lua_30lvl:RemoveOnDeath()
	return true
end

function modifier_tiny_tree_grab_lua_30lvl:DestroyOnExpire()
	return true
end

function modifier_tiny_tree_grab_lua_30lvl:OnCreated()
	if not IsServer() then
		return
	end
	self:SetStackCount(1)
	self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_tiny_tree_grab_lua_30lvl_checker", {duration = 120})
end

function modifier_tiny_tree_grab_lua_30lvl:OnRefresh()
	if not IsServer() then
		return
	end
	self:IncrementStackCount()
	self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_tiny_tree_grab_lua_30lvl_checker", {duration = 120})
end

function modifier_tiny_tree_grab_lua_30lvl:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS
	}
end

function modifier_tiny_tree_grab_lua_30lvl:GetModifierAttackRangeBonus()
	return self:GetStackCount() * 200
end

modifier_tiny_tree_grab_lua_30lvl_checker = class({})
--Classifications template
function modifier_tiny_tree_grab_lua_30lvl_checker:IsHidden()
	return true
end

function modifier_tiny_tree_grab_lua_30lvl_checker:IsDebuff()
	return false
end

function modifier_tiny_tree_grab_lua_30lvl_checker:IsPurgable()
	return false
end

function modifier_tiny_tree_grab_lua_30lvl_checker:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_tiny_tree_grab_lua_30lvl_checker:IsStunDebuff()
	return false
end

function modifier_tiny_tree_grab_lua_30lvl_checker:RemoveOnDeath()
	return true
end

function modifier_tiny_tree_grab_lua_30lvl_checker:DestroyOnExpire()
	return true
end

function modifier_tiny_tree_grab_lua_30lvl_checker:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_tiny_tree_grab_lua_30lvl_checker:OnDestroy()
	if not IsServer() then
		return
	end
	self:GetParent():FindModifierByName("modifier_tiny_tree_grab_lua_30lvl"):DecrementStackCount()
end