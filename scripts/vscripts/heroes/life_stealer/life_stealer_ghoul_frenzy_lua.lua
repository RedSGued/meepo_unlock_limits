life_stealer_ghoul_frenzy_lua = class({})

function life_stealer_ghoul_frenzy_lua:OnAbilityUpgrade(hUpgradeAbility)
	if not self.life_stealer_unfettered_30lvl and hUpgradeAbility:GetAbilityName() == "life_stealer_unfettered" and hUpgradeAbility:bIsUpgraded() then
		self.life_stealer_unfettered_30lvl = true
		local abi = self:GetCaster():AddAbility("life_stealer_unfettered_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("life_stealer_unfettered", "life_stealer_unfettered_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_life_stealer_unfettered_30lvl", {})
        self:GetCaster():RemoveAbilityByHandle(hUpgradeAbility)
        return
	end
	if not self.life_stealer_rage_30lvl and hUpgradeAbility:GetAbilityName() == "life_stealer_rage" and hUpgradeAbility:bIsUpgraded() then
		self.life_stealer_rage_30lvl = true
		local abi = self:GetCaster():AddAbility("life_stealer_rage_30lvl")
		abi:SetLevel(hUpgradeAbility:GetLevel())
		abi:StartCooldown(hUpgradeAbility:GetCooldownTimeRemaining())
		self:GetCaster():SwapAbilities("life_stealer_rage", "life_stealer_rage_30lvl", false, true)
		self:GetCaster():AddNewModifier_safe(self:GetCaster(), abi, "modifier_life_stealer_rage_30lvl", {})
        self:GetCaster():RemoveAbilityByHandle(hUpgradeAbility)
        return
	end
	if not self.life_stealer_infest_30lvl and hUpgradeAbility:GetAbilityName() == "life_stealer_infest" and hUpgradeAbility:bIsUpgraded() then
		self.life_stealer_infest_30lvl = true
		local abi = self:GetCaster():FindAbilityByName("life_stealer_infest_lua")
		if abi then
			abi:SetHidden(false)
		end
	end
end

LinkLuaModifier( "modifier_life_stealer_unfettered_30lvl", "heroes/life_stealer/modifier_life_stealer_rage_30lvl.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_life_stealer_rage_30lvl", "heroes/life_stealer/modifier_life_stealer_rage_30lvl.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_life_stealer_rage_30lvl_leashed", "heroes/life_stealer/modifier_life_stealer_rage_30lvl.lua", LUA_MODIFIER_MOTION_NONE )

function life_stealer_ghoul_frenzy_lua:Precache(context)
    PrecacheResource("particle", "particles/heroes/lifestealer/binding.vpcf", context)
end

function life_stealer_ghoul_frenzy_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "life_stealer_ghoul_frenzy_30lvl"
	end
	return "life_stealer_ghoul_frenzy"
end

function life_stealer_ghoul_frenzy_lua:GetBehavior()
	if self:bIsUpgraded() then
		return DOTA_ABILITY_BEHAVIOR_UNIT_TARGET
	end
	return DOTA_ABILITY_BEHAVIOR_PASSIVE
end

function life_stealer_ghoul_frenzy_lua:GetCastRange(vLocation, hTarget)
	if self:bIsUpgraded() then
		return self:GetLevelSpecialValueFor("cast_range", min(self:GetLevel(), 3))
	end
	return 0
end

function life_stealer_ghoul_frenzy_lua:OnSpellStart()
    local target = self:GetCursorTarget()
    local distance = (target:GetOrigin()-self:GetCaster():GetOrigin()):Length2D()
    self.arc = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_generic_arc_lua",{
        target_x = target:GetOrigin().x,
        target_y = target:GetOrigin().y,
        distance = distance,
        speed = 900,
        height = GetGroundHeight(target:GetOrigin(), target) + 192,
        fix_end = false,
        fix_height = false,
        isStun = true,
        activity = ACT_DOTA_FLAIL,
        start_offset = GetGroundHeight(self:GetCaster():GetOrigin(), self:GetCaster()),
        end_offset = GetGroundHeight(target:GetOrigin(), target) + 192,
    })
    self.arc:SetEndCallback(function()
        target:AddNewModifier(self:GetCaster(), self, "modifier_life_stealer_ghoul_frenzy_lua_active", {duration = self:GetSpecialValueFor("duration")})
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_life_stealer_ghoul_frenzy_lua_caster", {duration = self:GetSpecialValueFor("duration"), target = target:entindex()})
    end)
    EmitSoundOn("Hero_MonkeyKing.TreeJump.Cast", self:GetCaster())
    EmitSoundOn("Hero_MonkeyKing.TreeJump.Tree", self:GetCaster())
end

function life_stealer_ghoul_frenzy_lua:GetIntrinsicModifierName()
	return "modifier_life_stealer_ghoul_frenzy_lua"
end

LinkLuaModifier( "modifier_life_stealer_ghoul_frenzy_lua", "heroes/life_stealer/life_stealer_ghoul_frenzy_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_life_stealer_ghoul_frenzy_lua_active", "heroes/life_stealer/life_stealer_ghoul_frenzy_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_life_stealer_ghoul_frenzy_lua_caster", "heroes/life_stealer/life_stealer_ghoul_frenzy_lua.lua", LUA_MODIFIER_MOTION_NONE )

modifier_life_stealer_ghoul_frenzy_lua = class({})
function modifier_life_stealer_ghoul_frenzy_lua:IsHidden() return true end
function modifier_life_stealer_ghoul_frenzy_lua:IsDebuff() return false end
function modifier_life_stealer_ghoul_frenzy_lua:IsPurgable() return false end
function modifier_life_stealer_ghoul_frenzy_lua:IsPurgeException() return false end
function modifier_life_stealer_ghoul_frenzy_lua:IsStunDebuff() return false end
function modifier_life_stealer_ghoul_frenzy_lua:RemoveOnDeath() return false end
function modifier_life_stealer_ghoul_frenzy_lua:DestroyOnExpire() return false end

function modifier_life_stealer_ghoul_frenzy_lua:OnCreated()
	self.parent = self:GetParent()
	self.movement_speed_bonus = self:GetAbility():GetSpecialValueFor("movement_speed_bonus")
	self.attack_speed_bonus = self:GetAbility():GetSpecialValueFor("attack_speed_bonus")
end

function modifier_life_stealer_ghoul_frenzy_lua:OnRefresh()
	self:OnCreated()
end

function modifier_life_stealer_ghoul_frenzy_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

function modifier_life_stealer_ghoul_frenzy_lua:GetModifierMoveSpeedBonus_Percentage()
	if not self.parent:PassivesDisabled() then
		return self.movement_speed_bonus
	end
end

function modifier_life_stealer_ghoul_frenzy_lua:GetModifierAttackSpeedBonus_Constant()
	if not self.parent:PassivesDisabled() then
		return self.attack_speed_bonus
	end
end

modifier_life_stealer_ghoul_frenzy_lua_active = class({})
--Classifications template
function modifier_life_stealer_ghoul_frenzy_lua_active:IsHidden()
    return false
end

function modifier_life_stealer_ghoul_frenzy_lua_active:IsDebuff()
    return true
end

function modifier_life_stealer_ghoul_frenzy_lua_active:IsPurgable()
    return false
end

function modifier_life_stealer_ghoul_frenzy_lua_active:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_life_stealer_ghoul_frenzy_lua_active:IsStunDebuff()
    return false
end

function modifier_life_stealer_ghoul_frenzy_lua_active:RemoveOnDeath()
    return true
end

function modifier_life_stealer_ghoul_frenzy_lua_active:DestroyOnExpire()
    return true
end

function modifier_life_stealer_ghoul_frenzy_lua_active:OnCreated()
    if not IsServer() then
        return
    end
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    self:StartIntervalThink(1)
    self:OnIntervalThink()
end

function modifier_life_stealer_ghoul_frenzy_lua_active:OnIntervalThink()
    self:GetCaster():PerformAttack(self:GetParent(), true, true, true, true, false, false, true)
    if self:GetRemainingTime() > 0.5 then
        direction = RandomVector(600)
        -- self:GetParent():Stop()
        self:GetCaster():StartGestureWithPlaybackRate(ACT_DOTA_LIFESTEALER_ASSIMILATE, 0.5)
        self:GetParent():MoveToPosition(self:GetParent():GetAbsOrigin() + direction)
        -- self:GetParent():SetForwardVector(direction)
        -- self:GetParent():AddNewModifier(self:GetCaster(), self, "modifier_generic_arc_lua",{ 
        --     dir_x = direction.x,
        --     dir_y = direction.y,
        --     distance = 300,
        --     duration = 1,
        --     height = 0,
        --     fix_end = true,
        --     isStun = true,
        --     isForward = true,
        --     activity = ACT_DOTA_RUN,
        -- })
    end
end

function modifier_life_stealer_ghoul_frenzy_lua_active:OnDestroy()
    if not IsServer() then
        return
    end
    self:GetParent():Stop()
end

function modifier_life_stealer_ghoul_frenzy_lua_active:CheckState()
    return {
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
    }
end

function modifier_life_stealer_ghoul_frenzy_lua_active:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION
    }
end

function modifier_life_stealer_ghoul_frenzy_lua_active:GetOverrideAnimation()
    return ACT_DOTA_FLAIL
end

modifier_life_stealer_ghoul_frenzy_lua_caster = class({})
--Classifications template
function modifier_life_stealer_ghoul_frenzy_lua_caster:IsHidden()
    return true
end

function modifier_life_stealer_ghoul_frenzy_lua_caster:IsDebuff()
    return false
end

function modifier_life_stealer_ghoul_frenzy_lua_caster:IsPurgable()
    return false
end

function modifier_life_stealer_ghoul_frenzy_lua_caster:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_life_stealer_ghoul_frenzy_lua_caster:IsStunDebuff()
    return false
end

function modifier_life_stealer_ghoul_frenzy_lua_caster:RemoveOnDeath()
    return true
end

function modifier_life_stealer_ghoul_frenzy_lua_caster:DestroyOnExpire()
    return true
end

function modifier_life_stealer_ghoul_frenzy_lua_caster:OnCreated(data)
    if not IsServer() then
        return
    end
    MeepoBossMode:AddedOrdersModifier(self)
    self.target = EntIndexToHScript(data.target)
    self:StartIntervalThink(FrameTime())
end

function modifier_life_stealer_ghoul_frenzy_lua_caster:OnIntervalThink()
    if not self.target:IsAlive() then
        self:Destroy()
		return
    end
    local high = GetGroundHeight(self.target:GetOrigin(), self.target) + 192
    self:GetParent():SetOrigin(Vector(self.target:GetOrigin().x, self.target:GetOrigin().y, high))
end

function modifier_life_stealer_ghoul_frenzy_lua_caster:OnDestroy()
    if not IsServer() then
        return
    end
    self.target:RemoveModifierByName("modifier_life_stealer_ghoul_frenzy_lua_active")
    FindClearSpaceForUnit(self:GetCaster(), self:GetCaster():GetOrigin(), true)
end

function modifier_life_stealer_ghoul_frenzy_lua_caster:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

function modifier_life_stealer_ghoul_frenzy_lua_caster:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
    }
end

function modifier_life_stealer_ghoul_frenzy_lua_caster:GetOverrideAnimation()
    return ACT_DOTA_OVERRIDE_ABILITY_1
end

function modifier_life_stealer_ghoul_frenzy_lua_caster:GetModifierIncomingDamage_Percentage()
    return -self:GetAbility():GetSpecialValueFor("damage_reduction")
end

function modifier_life_stealer_ghoul_frenzy_lua_caster:OnOrder(data)
    if data.unit == self:GetParent() then
        self:Destroy()
    end
end