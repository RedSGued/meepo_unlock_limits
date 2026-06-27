LinkLuaModifier( "modifier_life_stealer_infest_lua", "heroes/life_stealer/life_stealer_infest_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_life_stealer_infest_lua_order_lock", "heroes/life_stealer/life_stealer_infest_lua.lua", LUA_MODIFIER_MOTION_NONE )

life_stealer_infest_lua = class({})

function life_stealer_infest_lua:Spawn()
	if not IsServer() then return end

	self:SetLevel(1)
end

function life_stealer_infest_lua:OnSpellStart()
	local caster = self:GetCaster()

	if self:GetCursorTarget():TriggerSpellAbsorb(self) then
		return
	end

	self.target = self:GetCursorTarget()
	local target = self:GetCursorTarget()
	local duration = self:GetSpecialValueFor("duration")

	EmitSoundOn("Hero_LifeStealer.Infest", self.target)
	local effectIndex1 = ParticleManager:CreateParticle("particles/units/heroes/hero_life_stealer/life_stealer_loadout.vpcf",PATTACH_CUSTOMORIGIN,caster)
	ParticleManager:SetParticleControl(effectIndex1,0,caster:GetOrigin())
	ParticleManager:SetParticleControl(effectIndex1,1,caster:GetOrigin())
	ParticleManager:ReleaseParticleIndex(effectIndex1)

	local tartget_id = self.target:GetPlayerOwnerID()
	local caster_id = caster:GetPlayerOwnerID()
	caster:AddNewModifier(caster, self, "modifier_life_stealer_infest_lua", {duration = (duration * (1 - self.target:GetStatusResistance())) + 0.1})
	local abi = self.target:AddAbility("life_stealer_consume_lua")
	abi:SetHidden(false)
	abi:SetAbilityIndex(1)
	abi.real_caster = caster
	self.target:AddNewModifier(caster, abi, "modifier_life_stealer_infest_lua_order_lock", {duration = (duration * (1 - self.target:GetStatusResistance())) + 0.1})
	-- self:GetCaster():SwapAbilities("life_stealer_infest_lua", "life_stealer_consume_lua", false, true)
	Timers:CreateTimer(FrameTime(),function()
		if not caster:HasModifier("modifier_life_stealer_infest_lua") then
			caster:SetControllableByPlayer(caster_id, true)
		else
			return FrameTime()
		end
	end)
	Timers:CreateTimer(FrameTime(),function()
		if not target:HasModifier("modifier_life_stealer_infest_lua_order_lock") then
			target:SetControllableByPlayer(tartget_id, true)
		else
			return FrameTime()
		end
	end)
end

modifier_life_stealer_infest_lua = class({})

LinkLuaModifier("modifier_life_stealer_infest_lua", "heroes/life_stealer/life_stealer_infest_lua", LUA_MODIFIER_MOTION_NONE)

function modifier_life_stealer_infest_lua:OnCreated()
	self.damage = self:GetAbility():GetSpecialValueFor("aoe_damage")
	self.regen = self:GetAbility():GetSpecialValueFor("max_hp_regen")

    if IsServer() then
		self.target = self:GetAbility():GetCursorTarget()
        self:GetParent():AddNoDraw()
		-- PlayerResource:SetOverrideSelectionEntity(self:GetCaster():GetPlayerID(), self.target)
		-- Timers:CreateTimer(0.2,function()
		-- 	PlayerResource:SetOverrideSelectionEntity(self:GetCaster():GetPlayerID(), nil)
		-- end)
		CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(self:GetParent():GetPlayerOwnerID()), "SelectUnit", {target = self.target:GetPlayerID()})
    end
end

function modifier_life_stealer_infest_lua:OnDestroy()
    if IsServer() then
		local parent = self:GetParent()
		local parentPos = parent:GetAbsOrigin()
        parent:RemoveNoDraw()
        local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_life_stealer/life_stealer_infest_emerge_bloody.vpcf", PATTACH_POINT, self.target)
		ParticleManager:SetParticleControl(pcf, PATTACH_POINT, parentPos)
        FindClearSpaceForUnit(parent, self.target:GetAbsOrigin(), false)
        -- local units = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self.target:GetAbsOrigin(), nil, self:GetAbility():GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
        -- for _,enemy in pairs(units) do
        --     ApplyDamage({
		-- 		victim = enemy,
		-- 		attacker = self:GetCaster(),
		-- 		damage = self.damage,
		-- 		damage_type = DAMAGE_TYPE_MAGICAL,
		-- 		damage_flags = DOTA_DAMAGE_FLAG_NONE,
		-- 		ability = self:GetAbility()
		-- 	})
        -- end
		-- self:GetCaster():SwapAbilities("life_stealer_infest_lua", "life_stealer_consume_lua", true, false)
		-- PlayerResource:SetOverrideSelectionEntity(self:GetCaster():GetPlayerID(), self:GetParent())
		-- PlayerResource:SetOverrideSelectionEntity(self:GetCaster():GetPlayerID(), nil)
		-- self:GetCaster():SetControllableByPlayer(self.target:GetPlayerID(), true)
		CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(self:GetParent():GetPlayerOwnerID()), "SelectUnit", {target = self:GetCaster():GetPlayerID()})
    end
end

function modifier_life_stealer_infest_lua:CheckState()
    return { 
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    	[MODIFIER_STATE_ROOTED] = true,
    	[MODIFIER_STATE_DISARMED] = true,
    	[MODIFIER_STATE_INVULNERABLE] = true,
    	[MODIFIER_STATE_ATTACK_IMMUNE] = true,
    	[MODIFIER_STATE_SILENCED] = true,

	}
end

function modifier_life_stealer_infest_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE 
	}
end

function modifier_life_stealer_infest_lua:GetModifierHealthRegenPercentage()
	return self.regen
end

life_stealer_consume_lua = class({})

function life_stealer_consume_lua:Spawn()
	if not IsServer() then return end

	self:SetLevel(1)

	local caster = self:GetCaster()
	Timers:CreateTimer(FrameTime(),function()
		if not caster:HasModifier("modifier_life_stealer_infest_lua_order_lock") then
			caster:RemoveAbilityByHandle(self)
		end
		return FrameTime()
	end)
end

function life_stealer_consume_lua:OnSpellStart()
	local caster = self:GetCaster()
	self:GetCaster():RemoveModifierByName("modifier_life_stealer_infest_lua_order_lock")
end

modifier_life_stealer_infest_lua_order_lock = class({})
function modifier_life_stealer_infest_lua_order_lock:IsHidden() return false end
function modifier_life_stealer_infest_lua_order_lock:IsDebuff() return true end
function modifier_life_stealer_infest_lua_order_lock:IsPurgable() return false end
function modifier_life_stealer_infest_lua_order_lock:IsPurgeException() return false end
function modifier_life_stealer_infest_lua_order_lock:IsStunDebuff() return false end
function modifier_life_stealer_infest_lua_order_lock:RemoveOnDeath() return true end
function modifier_life_stealer_infest_lua_order_lock:DestroyOnExpire() return true end

function modifier_life_stealer_infest_lua_order_lock:OnCreated()
	if not IsServer() then return end
	self:GetParent():SetControllableByPlayer(self:GetCaster():GetPlayerID(), true)
end

function modifier_life_stealer_infest_lua_order_lock:OnDestroy()
	if not IsServer() then return end
	self:GetCaster():RemoveModifierByName("modifier_life_stealer_infest_lua")
	self:GetParent():RemoveAbility("life_stealer_consume_lua")
end

function modifier_life_stealer_infest_lua_order_lock:CheckState()
	if IsServer() then 
		return {
			[MODIFIER_STATE_FAKE_ALLY] = true,
			[MODIFIER_STATE_ATTACK_ALLIES] = true,
			[MODIFIER_STATE_TETHERED] = true,
			[MODIFIER_STATE_PROVIDES_VISION] = true,
		}
	end
	return {
		[MODIFIER_STATE_FAKE_ALLY] = true,
		[MODIFIER_STATE_ATTACK_ALLIES] = true,
	}
end

function modifier_life_stealer_infest_lua_order_lock:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE_KILLCREDIT,
		MODIFIER_PROPERTY_PROVIDES_FOW_POSITION,
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE
	}
end

function modifier_life_stealer_infest_lua_order_lock:OnTakeDamageKillCredit(data)
	if data.attacker == self:GetParent() then
        if data.damage >= data.target:GetHealth() then
			data.target:Kill(self:GetAbility(), self:GetCaster())
        end
	end
end

function modifier_life_stealer_infest_lua_order_lock:GetModifierProvidesFOWVision()
	return 1
end

function modifier_life_stealer_infest_lua_order_lock:GetModifierTotalDamageOutgoing_Percentage()
	return 30
end

function modifier_life_stealer_infest_lua_order_lock:GetEffectName()
    return "particles/econ/items/lifestealer/ls_ti10_immortal/ls_ti10_immortal_infest_icon_glow.vpcf"
end

function modifier_life_stealer_infest_lua_order_lock:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end