item_maelstrom_gungir_monkey_king_bar = class({})

LinkLuaModifier("modifier_item_maelstrom_gungir_monkey_king_bar", 'items/item_maelstrom_gungir_monkey_king_bar.lua', LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_maelstrom_gungir_monkey_king_bar_root", 'items/item_maelstrom_gungir_monkey_king_bar.lua', LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_maelstrom_gungir_monkey_king_bar_strike", 'items/item_maelstrom_gungir_monkey_king_bar.lua', LUA_MODIFIER_MOTION_NONE)

function item_maelstrom_gungir_monkey_king_bar:GetIntrinsicModifierName()
	return "modifier_item_maelstrom_gungir_monkey_king_bar"
end

function item_maelstrom_gungir_monkey_king_bar:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function item_maelstrom_gungir_monkey_king_bar:OnSpellStart()
    local radius = self:GetSpecialValueFor("radius")
    local pos = self:GetCursorPosition()
    local info = {
        Target = target,
        Source = self:GetCaster(),
        Ability = self,
        EffectName = "particles/items3_fx/gleipnir_projectile.vpcf",
        iMoveSpeed = 1900,
        vSourceLoc= self:GetCaster():GetAbsOrigin(),
        bDodgeable = true
    }
    local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), pos, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP, 0, FIND_ANY_ORDER, false)
	for _,enemy in pairs(enemies) do
        info.Target = enemy
        ProjectileManager:CreateTrackingProjectile(info)
	end	
    self:GetCaster():EmitSound("Item.Gleipnir.Cast")
end

function item_maelstrom_gungir_monkey_king_bar:OnProjectileHit(target, vLocation)
    if target == nil then return end
    local duration = self:GetSpecialValueFor("duration")
    target:EmitSound("Item.Gleipnir.Target")
	target:AddNewModifier(self:GetCaster(), self, "modifier_item_maelstrom_gungir_monkey_king_bar_root", {duration = duration * (1 - target:GetStatusResistance())})
end

function item_maelstrom_gungir_monkey_king_bar:IsRefreshable()
	return false
end

function item_maelstrom_gungir_monkey_king_bar:GetCooldown(iLevel)
	return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
end

modifier_item_maelstrom_gungir_monkey_king_bar_root = class({})
function modifier_item_maelstrom_gungir_monkey_king_bar_root:IsHidden() return false end
function modifier_item_maelstrom_gungir_monkey_king_bar_root:IsDebuff() return true end
function modifier_item_maelstrom_gungir_monkey_king_bar_root:IsPurgable() return true end
function modifier_item_maelstrom_gungir_monkey_king_bar_root:IsPurgeException() return false end
function modifier_item_maelstrom_gungir_monkey_king_bar_root:IsStunDebuff() return false end
function modifier_item_maelstrom_gungir_monkey_king_bar_root:RemoveOnDeath() return true end
function modifier_item_maelstrom_gungir_monkey_king_bar_root:DestroyOnExpire() return true end

function modifier_item_maelstrom_gungir_monkey_king_bar_root:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = true
    }
end

function modifier_item_maelstrom_gungir_monkey_king_bar_root:GetEffectName()
    return "particles/items3_fx/gleipnir_root.vpcf"
end

--------------------------------------------------------------------------------
--------------------------------------------------------------------------------

modifier_item_maelstrom_gungir_monkey_king_bar_strike = class({})

function modifier_item_maelstrom_gungir_monkey_king_bar_strike:IsHidden()		return true end
function modifier_item_maelstrom_gungir_monkey_king_bar_strike:IsPurgable()		return false end
function modifier_item_maelstrom_gungir_monkey_king_bar_strike:RemoveOnDeath()	return false end
function modifier_item_maelstrom_gungir_monkey_king_bar_strike:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_maelstrom_gungir_monkey_king_bar_strike:OnCreated(keys)
	self.static_damage	 	= self:GetAbility():GetSpecialValueFor("chain_damage")
	self.illusion_multiplier_pct	 	= self:GetAbility():GetSpecialValueFor("illusion_multiplier_pct") / 100
	self.static_radius		= self:GetAbility():GetSpecialValueFor("chain_radius")
	self.static_strikes		= self:GetAbility():GetSpecialValueFor("chain_strikes") - 1
	self.jump_delay			= self:GetAbility():GetSpecialValueFor("chain_delay")

	self.starting_unit_entindex	= keys.starting_unit_entindex
	
	self.units_affected			= {}
	if not IsServer() then return end
	if self.starting_unit_entindex and EntIndexToHScript(self.starting_unit_entindex) then
		self.current_unit						= EntIndexToHScript(self.starting_unit_entindex)
		self.units_affected[self.current_unit]	= 1
		local damage = self.static_damage
		if self.current_unit:HasModifier("modifier_item_maelstrom_gungir_monkey_king_bar_root") then
			damage = damage * 2
		end
		if self.current_unit:IsIllusion() then
			ApplyDamage({
				victim 			= self.current_unit,
				damage 			= damage * self.illusion_multiplier_pct,
				damage_type		= DAMAGE_TYPE_MAGICAL,
				damage_flags 	= damage_flags,
				attacker 		= self:GetCaster(),
				ability 		= self:GetAbility()
			})
		else
			ApplyDamage({
				victim 			= self.current_unit,
				damage 			= damage,
				damage_type		= DAMAGE_TYPE_MAGICAL,
				damage_flags 	= damage_flags,
				attacker 		= self:GetCaster(),
				ability 		= self:GetAbility()
			})
		end
		self.current_unit:EmitSound("Item.Maelstrom.Chain_Lightning.Jump")
		self.current_unit:EmitSound("Item.Maelstrom.Chain_Lightning")
	else
		self:Destroy()
		return
	end
	
	self.unit_counter = 0
	
	self:StartIntervalThink(self.jump_delay)
end

function modifier_item_maelstrom_gungir_monkey_king_bar_strike:OnIntervalThink()
	self.zapped = false
	if self.current_unit and (self.unit_counter >= self.static_strikes and self.static_strikes > 0) or not self.zapped then
		for _, enemy in pairs(FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self.current_unit:GetAbsOrigin(), nil, self.static_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false)) do
			if not self.units_affected[enemy] and enemy ~= self.current_unit and enemy ~= self.previous_unit then
				enemy:EmitSound("Item.Maelstrom.Chain_Lightning.Jump")
				enemy:EmitSound("Item.Maelstrom.Chain_Lightning")
				
				self.lightning_particle = ParticleManager:CreateParticle("particles/items_fx/chain_lightning.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.current_unit)
				ParticleManager:SetParticleControlEnt(self.lightning_particle, 0, self.current_unit, PATTACH_POINT_FOLLOW, "attach_hitloc", self.current_unit:GetAbsOrigin(), true)
				ParticleManager:SetParticleControlEnt(self.lightning_particle, 1, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", enemy:GetAbsOrigin(), true)
				ParticleManager:SetParticleControl(self.lightning_particle, 62, Vector(2, 0, 2))
				ParticleManager:ReleaseParticleIndex(self.lightning_particle)
				
				self.unit_counter						= self.unit_counter + 1
				self.previous_unit						= self.current_unit
				self.current_unit						= enemy
				
				if self.units_affected[self.current_unit] then
					self.units_affected[self.current_unit]	= self.units_affected[self.current_unit] + 1
				else
					self.units_affected[self.current_unit]	= 1
				end
				
				self.zapped								= true
				local damage = self.static_damage
				if enemy:HasModifier("modifier_item_maelstrom_gungir_monkey_king_bar_root") then
					damage = damage * 2
				end
				if enemy:IsIllusion() then
					ApplyDamage({
						victim 			= enemy,
						damage 			= damage * self.illusion_multiplier_pct,
						damage_type		= DAMAGE_TYPE_MAGICAL,
						damage_flags 	= DOTA_DAMAGE_FLAG_NONE,
						attacker 		= self:GetCaster(),
					})
				else
					ApplyDamage({
						victim 			= enemy,
						damage 			= damage,
						damage_type		= DAMAGE_TYPE_MAGICAL,
						damage_flags 	= DOTA_DAMAGE_FLAG_NONE,
						attacker 		= self:GetCaster(),
					})
				end
				break
			end
		end
		
		if (self.unit_counter >= self.static_strikes and self.static_strikes > 0) or not self.zapped then
			self:StartIntervalThink(-1)
			self:Destroy()
		end
	end
end

--------------------------------------------------------------------------------
--------------------------------------------------------------------------------

modifier_item_maelstrom_gungir_monkey_king_bar = class({})

function modifier_item_maelstrom_gungir_monkey_king_bar:IsHidden()
	return true
end

function modifier_item_maelstrom_gungir_monkey_king_bar:IsPurgable()
	return false
end

function modifier_item_maelstrom_gungir_monkey_king_bar:RemoveOnDeath()	
	return false 
end

function modifier_item_maelstrom_gungir_monkey_king_bar:OnCreated()
	self.parent = self:GetParent()
	self.bonus_damage		 = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.bonus_attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
	self.chain_chance	 	= self:GetAbility():GetSpecialValueFor("chain_chance")
	self.chain_strikes	 	= self:GetAbility():GetSpecialValueFor("chain_strikes")
	self.chain_damage	 	= self:GetAbility():GetSpecialValueFor("chain_damage")
	self.chain_radius		= self:GetAbility():GetSpecialValueFor("chain_radius")
	self.chain_cooldown		= self:GetAbility():GetSpecialValueFor("chain_cooldown")
	self.bonus_intellect		= self:GetAbility():GetSpecialValueFor("bonus_intellect")
	self.bonus_hp		= self:GetAbility():GetSpecialValueFor("bonus_hp")
	self.bonus_chance = self:GetAbility():GetSpecialValueFor("bonus_chance")
	self.bonus_chance_damage = self:GetAbility():GetSpecialValueFor("bonus_chance_damage")
end

function modifier_item_maelstrom_gungir_monkey_king_bar:OnRefresh()
	self.bonus_damage		 = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.bonus_attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
	self.chain_chance	 	= self:GetAbility():GetSpecialValueFor("chain_chance")
	self.chain_strikes	 	= self:GetAbility():GetSpecialValueFor("chain_strikes")
	self.chain_damage	 	= self:GetAbility():GetSpecialValueFor("chain_damage")
	self.chain_radius		= self:GetAbility():GetSpecialValueFor("chain_radius")
	self.chain_cooldown		= self:GetAbility():GetSpecialValueFor("chain_cooldown")
	self.bonus_intellect		= self:GetAbility():GetSpecialValueFor("bonus_intellect")
	self.bonus_hp		= self:GetAbility():GetSpecialValueFor("bonus_hp")
	self.bonus_chance = self:GetAbility():GetSpecialValueFor("bonus_chance")
	self.bonus_chance_damage = self:GetAbility():GetSpecialValueFor("bonus_chance_damage")
end

function modifier_item_maelstrom_gungir_monkey_king_bar:DeclareFunctions()
	return{
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_MAGICAL,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_HEALTH_BONUS
	}
end

function modifier_item_maelstrom_gungir_monkey_king_bar:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_maelstrom_gungir_monkey_king_bar:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_attack_speed
end

function modifier_item_maelstrom_gungir_monkey_king_bar:OnIntervalThink()
	self:StartIntervalThink(-1)
	self.bChainCooldown = false
end

function modifier_item_maelstrom_gungir_monkey_king_bar:CustomOnAttackLanded(data)
	if data.attacker ~= self:GetParent() then return end
	if data.attacker:GetTeamNumber()==data.target:GetTeamNumber() then return end
	if data.target:IsOther() or data.target:IsBuilding() then return end

	local check_active = data.target:HasModifier("modifier_item_maelstrom_gungir_monkey_king_bar_root")
	if (RollPseudoRandomPercentage(self.chain_chance, DOTA_PSEUDO_RANDOM_ITEM_MAELSTROM, self:GetCaster()) or check_active) and not self.bChainCooldown and not self:GetParent():IsIllusion() then

		self:GetParent():EmitSound("Item.Maelstrom.Chain_Lightning")
	
		self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_maelstrom_gungir_monkey_king_bar_strike", {starting_unit_entindex	= data.target:entindex()})
		if not check_active then
			self.bChainCooldown = true
			
			self:StartIntervalThink(self.chain_cooldown)
		end
	end
end

function modifier_item_maelstrom_gungir_monkey_king_bar:GetModifierProcAttack_BonusDamage_Magical(keys)
	if not self:GetParent():IsIllusion() and not keys.target:IsBuilding() and RollPercentage(self.bonus_chance) then
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, keys.target, self.bonus_chance_damage, nil)
		self:GetParent():EmitSound("DOTA_Item.MKB.proc")
		return self.bonus_chance_damage
	end
end

function modifier_item_maelstrom_gungir_monkey_king_bar:GetModifierBonusStats_Intellect()
	return self.bonus_intellect
end

function modifier_item_maelstrom_gungir_monkey_king_bar:GetModifierHealthBonus()
	return self.bonus_hp
end

function modifier_item_maelstrom_gungir_monkey_king_bar:CheckState()
	return {
		[MODIFIER_STATE_CANNOT_MISS] = true
	}
end