item_octarine_refresher_linken = class({})

function item_octarine_refresher_linken:GetIntrinsicModifierName()
    return "modifier_item_octarine_refresher_linken"
end

function item_octarine_refresher_linken:OnSpellStart()
    local caster = self:GetCaster()
	caster:EmitSound( "DOTA_Item.Refresher.Activate" )
	local particle = ParticleManager:CreateParticle("particles/items2_fx/refresher.vpcf", PATTACH_CUSTOMORIGIN, caster)
	ParticleManager:SetParticleControlEnt( particle, 0, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", caster:GetOrigin(), true )
	ParticleManager:ReleaseParticleIndex(particle)
	
	-- Put ability exemption in here
	local exempt_ability_table = {
		--dazzle_good_juju = true,
		-- riki_permanent_invisibility = true,
		-- tinker_rearm = true,
		-- treant_natures_guise = true
	}
	
	-- Put item exemption in here
	local exempt_item_table = {
		-- item_ex_machina = true,
		-- item_refresher_lua = true,
		-- item_refresher_shard = true,
		-- item_tranquil_boots = true,
	}
	
	-- Reset cooldown for abilities that is not rearm
	for i = 0, caster:GetAbilityCount() - 1 do
		local ability = caster:GetAbilityByIndex(i)
		if ability and not exempt_ability_table[ability:GetAbilityName()] and ability:IsRefreshable() then
			ability:RefreshCharges()
			ability:EndCooldown()
		end
	end
	
	local t = {}
	-- Reset cooldown for items that are not in backpack
	for i = DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_9 do
		local item = caster:GetItemInSlot(i)
		if item then
			if item:GetAbilityName() ~= "item_black_king_bar" then
				if item ~= self and item:IsRefreshable() then
					if item:GetAbilityName() ~= "item_refresher_lua" then
						if item:GetAbilityName() == "item_hand_of_midas_lua" then
							-- item:SetCurrentCharges(item:GetCurrentCharges() + 2)
						else
							item:RefreshCharges()
						end
						item:EndCooldown()
					elseif item:GetAbilityName() == "item_refresher_lua" then
						table.insert( t, item )
					end
				end
			end
		end
	end
	if map_edge.IsStashUnlocked then
        for i=DOTA_ITEM_STASH_MIN, DOTA_ITEM_STASH_MAX do
            local item = self:GetCaster():GetItemInSlot(i)
			if item then
				if item:GetAbilityName() ~= "item_black_king_bar" then
					if item ~= self and item:IsRefreshable() then
						if item:GetAbilityName() ~= "item_refresher_lua" then
							if item:GetAbilityName() == "item_hand_of_midas_lua" then
								-- item:SetCurrentCharges(item:GetCurrentCharges() + 2)
							else
								item:RefreshCharges()
							end
							item:EndCooldown()
						elseif item:GetAbilityName() == "item_refresher_lua" then
							table.insert( t, item )
						end
					end
				end
			end
        end
    end
	table.sort( t, function( a, b ) return a:GetCooldownTimeRemaining() > b:GetCooldownTimeRemaining() end )
	for _, item in ipairs( t ) do
		local cd = item:GetCooldownTimeRemaining()
		if cd <= 0 then
			item:EndCooldown()
		else
			item:EndCooldown()
			item:StartCooldown(cd)
		end
	end
	-- Reset TP scroll cooldown
	local tp_scroll = caster:GetItemInSlot(DOTA_ITEM_TP_SCROLL)
	if tp_scroll and tp_scroll:GetAbilityName() == "item_tpscroll" then
		tp_scroll:EndCooldown()
	end
	
	-- Reset neutral item cooldown
	local neutral_item = caster:GetItemInSlot(DOTA_ITEM_NEUTRAL_ACTIVE_SLOT)
	if neutral_item and not exempt_item_table[neutral_item:GetAbilityName()] then
		neutral_item:RefreshCharges()
		neutral_item:EndCooldown()
	end
end

function item_octarine_refresher_linken:IsRefreshable()
	return false
end

function item_octarine_refresher_linken:GetCooldown(iLevel)
	return self:GetSpecialValueFor("AbilityCooldown") / self:GetCaster():GetCooldownReduction()
end

modifier_item_octarine_refresher_linken = class({})

LinkLuaModifier("modifier_item_octarine_refresher_linken", "items/item_octarine_refresher_linken.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_octarine_refresher_linken_cooldown", "items/item_octarine_refresher_linken.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_octarine_refresher_linken_cooldown_absorb", "items/item_octarine_refresher_linken.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_octarine_refresher_linken:IsHidden()
    return true
end

function modifier_item_octarine_refresher_linken:IsDebuff()
    return false
end

function modifier_item_octarine_refresher_linken:IsPurgable()
    return false
end

function modifier_item_octarine_refresher_linken:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_octarine_refresher_linken:IsStunDebuff()
    return false
end

function modifier_item_octarine_refresher_linken:RemoveOnDeath()
    return false
end

function modifier_item_octarine_refresher_linken:DestroyOnExpire()
    return false
end

function modifier_item_octarine_refresher_linken:OnCreated()
	self.parent = self:GetParent()
    self.bonus_mana_regen = self:GetAbility():GetSpecialValueFor("bonus_mana_regen")
    self.bonus_health = self:GetAbility():GetSpecialValueFor("bonus_health")
    self.bonus_cooldown = self:GetAbility():GetSpecialValueFor("bonus_cooldown")
    self.bonus_mana = self:GetAbility():GetSpecialValueFor("bonus_mana")
    self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
    self.bonus_all_stats = self:GetAbility():GetSpecialValueFor("bonus_all_stats")
    self.instant_refresh_cooldown = self:GetAbility():GetSpecialValueFor("instant_refresh_cooldown")
    self.block_cooldown = self:GetAbility():GetSpecialValueFor("block_cooldown")
end

function modifier_item_octarine_refresher_linken:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,

		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,

		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,

		MODIFIER_PROPERTY_ABSORB_SPELL,

        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
    }
end

function modifier_item_octarine_refresher_linken:GetModifierConstantManaRegen()
    return self.bonus_mana_regen
end

function modifier_item_octarine_refresher_linken:GetModifierHealthBonus()
    return self.bonus_health
end

function modifier_item_octarine_refresher_linken:GetModifierPercentageCooldown()
    if self.parent:HasModifier("modifier_item_octarine_core_x3") then return 0 end
	return self.bonus_cooldown
end

function modifier_item_octarine_refresher_linken:GetModifierManaBonus()
    return self.bonus_mana
end

function modifier_item_octarine_refresher_linken:GetModifierPreAttack_BonusDamage()
    return self.bonus_damage
end

function modifier_item_octarine_refresher_linken:GetModifierBonusStats_Strength()
	return self.bonus_all_stats
end

function modifier_item_octarine_refresher_linken:GetModifierBonusStats_Agility()
	return self.bonus_all_stats
end

function modifier_item_octarine_refresher_linken:GetModifierBonusStats_Intellect()
	return self.bonus_all_stats
end

function modifier_item_octarine_refresher_linken:GetAbsorbSpell(data)
	if self:GetParent():HasModifier("modifier_item_octarine_refresher_linken_cooldown_absorb") then return 0 end
	if data.ability:GetCaster():GetTeam() == self:GetParent():GetTeam() then return end
	local particle = ParticleManager:CreateParticle("particles/items_fx/immunity_sphere.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControlEnt(particle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(particle)

	self:GetCaster():EmitSound("DOTA_Item.LinkensSphere.Activate")

	self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_item_octarine_refresher_linken_cooldown_absorb", {duration = self.block_cooldown})

	return 1
end

function modifier_item_octarine_refresher_linken:CustomOnAbilityFullyCast( params )
    if params.unit == self:GetParent() then
        if params.ability and params.ability:IsItem() then
			return
		end
        if self:GetParent():HasModifier("modifier_item_octarine_refresher_linken_cooldown") then return end
        if self:GetAbility():IsFullyCastable() then
            local useless_abilities = 
            {
                "ability_lamp_use",
                "ability_pluck_famango",
                "twin_gate_portal_warp",
                "backdoor_protection",
                "ability_capture",
                "filler_ability",
            } 
            for k,v in pairs(useless_abilities) do
                if params.ability:GetAbilityName() == v then
                    return
                end
            end
            local particle = ParticleManager:CreateParticle("particles/items2_fx/refresher.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
            ParticleManager:SetParticleControlEnt(particle, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
            ParticleManager:ReleaseParticleIndex(particle)
            EmitSoundOn("DOTA_Item.Refresher.Activate", self:GetCaster())
            self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_item_octarine_refresher_linken_cooldown", {duration = self.instant_refresh_cooldown})
            params.ability:EndCooldown()
        end
    end
end

modifier_item_octarine_refresher_linken_cooldown = class({})
function modifier_item_octarine_refresher_linken_cooldown:IsHidden() return false end
function modifier_item_octarine_refresher_linken_cooldown:IsDebuff() return true end
function modifier_item_octarine_refresher_linken_cooldown:IsPurgable() return false end
function modifier_item_octarine_refresher_linken_cooldown:IsPurgeException() return false end
function modifier_item_octarine_refresher_linken_cooldown:IsStunDebuff() return false end
function modifier_item_octarine_refresher_linken_cooldown:RemoveOnDeath() return false end
function modifier_item_octarine_refresher_linken_cooldown:DestroyOnExpire() return true end

modifier_item_octarine_refresher_linken_cooldown_absorb = class({})
function modifier_item_octarine_refresher_linken_cooldown_absorb:IsHidden() return false end
function modifier_item_octarine_refresher_linken_cooldown_absorb:IsDebuff() return true end
function modifier_item_octarine_refresher_linken_cooldown_absorb:IsPurgable() return false end
function modifier_item_octarine_refresher_linken_cooldown_absorb:IsPurgeException() return false end
function modifier_item_octarine_refresher_linken_cooldown_absorb:IsStunDebuff() return false end
function modifier_item_octarine_refresher_linken_cooldown_absorb:RemoveOnDeath() return false end
function modifier_item_octarine_refresher_linken_cooldown_absorb:DestroyOnExpire() return true end