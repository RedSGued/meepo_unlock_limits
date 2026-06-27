item_refresher_lua = class({})

function item_refresher_lua:GetIntrinsicModifierName()
	return "modifier_item_refresher_lua"
end

function item_refresher_lua:Spawn()
	if not IsServer() then
		return
	end
	Timers:CreateTimer(0.03,function()
		-- self:EndCooldown()
	end)
end

function item_refresher_lua:OnSpellStart()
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

modifier_item_refresher_lua = class({})

LinkLuaModifier("modifier_item_refresher_lua", "items/item_refresher_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_refresher_lua:IsHidden()
	return true
end

function modifier_item_refresher_lua:IsDebuff()
	return false
end

function modifier_item_refresher_lua:IsPurgable()
	return false
end

function modifier_item_refresher_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_refresher_lua:IsStunDebuff()
	return false
end

function modifier_item_refresher_lua:RemoveOnDeath()
	return false
end

function modifier_item_refresher_lua:DestroyOnExpire()
	return false
end

function modifier_item_refresher_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_refresher_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
	}
end

function modifier_item_refresher_lua:GetModifierPreAttack_BonusDamage()
	return self:GetAbility():GetSpecialValueFor("bonus_damage")
end

function modifier_item_refresher_lua:GetModifierConstantHealthRegen()
	return self:GetAbility():GetSpecialValueFor("bonus_health_regen")
end

function modifier_item_refresher_lua:GetModifierConstantManaRegen()
	return self:GetAbility():GetSpecialValueFor("bonus_mana_regen")
end
