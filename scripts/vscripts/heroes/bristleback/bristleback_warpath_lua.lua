LinkLuaModifier( "modifier_bristleback_warpath_lua", "heroes/bristleback/bristleback_warpath_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_bristleback_warpath_lua_instic", "heroes/bristleback/bristleback_warpath_lua.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_bristleback_warpath_reborn_cooldown", "heroes/bristleback/bristleback_warpath_lua.lua", LUA_MODIFIER_MOTION_NONE )

bristleback_warpath_lua = class({})

function bristleback_warpath_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then return "bristleback_warpath_30lvl" end
    return "bristleback_warpath"
end

function bristleback_warpath_lua:GetBehavior()
	if self:GetSpecialValueFor("active_bonus_attack_percent") > 0 then
		return DOTA_ABILITY_BEHAVIOR_NO_TARGET
	end
	return DOTA_ABILITY_BEHAVIOR_PASSIVE 
end

function bristleback_warpath_lua:OnSpellStart()
    local duration = self:GetSpecialValueFor("active_duration")
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_bristleback_warpath_active", {duration = duration})
    self:AddStack()
end

function bristleback_warpath_lua:AddStack()
    local duration = self:GetSpecialValueFor("stack_duration")
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_bristleback_warpath_lua", {duration = duration})
end

function bristleback_warpath_lua:GetIntrinsicModifierName()
    if self:bIsUpgraded() then
        return "modifier_bristleback_warpath_lua_instic"
    end
end

modifier_bristleback_warpath_lua = class({})
--Classifications template
function modifier_bristleback_warpath_lua:IsHidden()
    return false
end

function modifier_bristleback_warpath_lua:IsDebuff()
    return false
end

function modifier_bristleback_warpath_lua:IsPurgable()
    return false
end

function modifier_bristleback_warpath_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_bristleback_warpath_lua:IsStunDebuff()
    return false
end

function modifier_bristleback_warpath_lua:RemoveOnDeath()
    return true
end

function modifier_bristleback_warpath_lua:DestroyOnExpire()
    return true
end

function modifier_bristleback_warpath_lua:OnCreated()
    if not IsServer() then
        return
    end
    self.max_stacks = self:GetAbility():GetSpecialValueFor("max_stacks")
    self.stack_duration = self:GetAbility():GetSpecialValueFor("stack_duration")
    self:SetStackCount(1)
	self.tbl = {}
	table.insert(self.tbl, GameRules:GetGameTime())
    self:StartIntervalThink(FrameTime())
end

function modifier_bristleback_warpath_lua:OnRefresh()
    if not IsServer() then
        return
    end
    self.max_stacks = self:GetAbility():GetSpecialValueFor("max_stacks")
    self.stack_duration = self:GetAbility():GetSpecialValueFor("stack_duration")
	table.insert(self.tbl, GameRules:GetGameTime())
    self:SetStackCount(min(self:GetStackCount() + 1, self.max_stacks))
end

function modifier_bristleback_warpath_lua:OnIntervalThink()
	while (self.tbl[1] + self.stack_duration) < GameRules:GetGameTime() do
		table.remove(self.tbl, 1)
        self:SetStackCount(min(#self.tbl, self.max_stacks))
		if #self.tbl <= 0 then
			self:Destroy()
		end
	end
end

function modifier_bristleback_warpath_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_bristleback_warpath_lua:GetModifierPreAttack_BonusDamage()
    local mult = 1
    if self:GetCaster():HasModifier("modifier_bristleback_warpath_active") then
        mult = mult + 0.5
    end
    if self:GetCaster():HasModifier("modifier_invulnerable") then
        mult = mult + 1
    end
    return self:GetStackCount() * self:GetAbility():GetSpecialValueFor("damage_per_stack") * mult
end

function modifier_bristleback_warpath_lua:GetModifierMoveSpeedBonus_Percentage()
    local mult = 1
    if self:GetCaster():HasModifier("modifier_bristleback_warpath_active") then
        mult = mult + 0.5
    end
    if self:GetCaster():HasModifier("modifier_invulnerable") then
        mult = mult + 1
    end
    return self:GetStackCount() * self:GetAbility():GetSpecialValueFor("move_speed_per_stack") * mult
end

modifier_bristleback_warpath_lua_instic = class({})
--Classifications template
function modifier_bristleback_warpath_lua_instic:IsHidden()
    return true
end

function modifier_bristleback_warpath_lua_instic:IsDebuff()
    return false
end

function modifier_bristleback_warpath_lua_instic:IsPurgable()
    return false
end

function modifier_bristleback_warpath_lua_instic:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_bristleback_warpath_lua_instic:IsStunDebuff()
    return false
end

function modifier_bristleback_warpath_lua_instic:RemoveOnDeath()
    return false
end

function modifier_bristleback_warpath_lua_instic:DestroyOnExpire()
    return false
end

function modifier_bristleback_warpath_lua_instic:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MIN_HEALTH,
		MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end

function modifier_bristleback_warpath_lua_instic:GetMinHealth()
	if not self:GetCaster():HasModifier("modifier_bristleback_warpath_reborn_cooldown") then
		return 1
	end
	return 0
end

function modifier_bristleback_warpath_lua_instic:CustomOnTakeDamage(data)
	if data.unit == self:GetParent() then
		if not self:GetCaster():HasModifier("modifier_bristleback_warpath_reborn_cooldown") and self:GetParent():GetHealth() <= 5 then
            self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_bristleback_warpath_reborn_cooldown", {duration = 60})
            local mod = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invulnerable", {duration = 4})
            local pcf = ParticleManager:CreateParticle("particles/econ/items/bloodseeker/bloodseeker_eztzhok_weapon/bloodseeker_bloodrage_eztzhok.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
            mod:AddParticle(pcf, false, false, -1, false, false)
            EmitSoundOn("Hero_LifeStealer.Rage", self:GetParent())
        end
	end
end

modifier_bristleback_warpath_reborn_cooldown = class({})
--Classifications template
function modifier_bristleback_warpath_reborn_cooldown:IsHidden()
    return false
end

function modifier_bristleback_warpath_reborn_cooldown:IsDebuff()
    return true
end

function modifier_bristleback_warpath_reborn_cooldown:IsPurgable()
    return false
end

function modifier_bristleback_warpath_reborn_cooldown:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_bristleback_warpath_reborn_cooldown:IsStunDebuff()
    return false
end

function modifier_bristleback_warpath_reborn_cooldown:RemoveOnDeath()
    return false
end

function modifier_bristleback_warpath_reborn_cooldown:DestroyOnExpire()
    return true
end
