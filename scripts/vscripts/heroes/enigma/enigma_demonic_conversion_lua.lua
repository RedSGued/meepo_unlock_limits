LinkLuaModifier("modifier_enigma_demonic_conversion_lua_creep", "heroes/enigma/enigma_demonic_conversion_lua", LUA_MODIFIER_MOTION_NONE)

enigma_demonic_conversion_lua = class({})

function enigma_demonic_conversion_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "enigma_demonic_conversion_30lvl"
	end
	return "enigma_demonic_conversion"
end

function enigma_demonic_conversion_lua:OnSpellStart()
	self:OnSpellStart_point(self:GetCursorPosition())
end

function enigma_demonic_conversion_lua:OnSpellStart_point(point)
	self:GetCaster():EmitSound("Hero_Enigma.Demonic_Conversion")
	local eidolon_count = self:GetSpecialValueFor("spawn_count")
	if eidolon_count > 0 then
		for i=1, eidolon_count do
			self:CreateEidolon(point, i, true)
		end
	end
end

function enigma_demonic_conversion_lua:CreateEidolon(vLocation, count, should_split)
    local split_attack_count = self:GetSpecialValueFor("split_attack_count")
    local spawn_point = vLocation + RandomVector(self:GetSpecialValueFor("spawn_offset"))
	local eidolon = CreateUnitByName("npc_dota_lesser_eidolon", spawn_point, true, nil, nil, self:GetCaster():GetTeamNumber())
	eidolon:AddNewModifier(self:GetCaster(), self, "modifier_kill", {duration = 40})
	eidolon:SetOwner(self:GetCaster())
    if self:GetCaster():IsRealHero() then
	    eidolon:SetControllableByPlayer(self:GetCaster():GetPlayerID(), true)
    end
	FindClearSpaceForUnit(eidolon, spawn_point, true)
    if should_split then
	    eidolon:AddNewModifier(self:GetCaster(), self, "modifier_demonic_conversion", {duration = 40, allowsplit = split_attack_count})
	end
    eidolon:AddNewModifier(self:GetCaster(), self, "modifier_enigma_demonic_conversion_lua_creep", {})
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_enigma/enigma_demonic_conversion.vpcf", PATTACH_ABSORIGIN_FOLLOW, eidolon)
    ParticleManager:SetParticleControl(particle, 1, spawn_point)
    ParticleManager:ReleaseParticleIndex(particle)
end

modifier_enigma_demonic_conversion_lua_creep = class({})
function modifier_enigma_demonic_conversion_lua_creep:IsHidden() return true end
function modifier_enigma_demonic_conversion_lua_creep:IsPurgable() return false end
function modifier_enigma_demonic_conversion_lua_creep:IsPurgeException() return false end
function modifier_enigma_demonic_conversion_lua_creep:OnCreated()
    self.ability = self:GetAbility()
	if not IsServer() then return end
    self.parent = self:GetParent()
    local damage = self:GetAbility():GetSpecialValueFor("eidelon_base_damage") + self:GetAbility():GetSpecialValueFor("eidolon_bonus_damage")
    local health = self:GetAbility():GetSpecialValueFor("eidelon_max_health") + (self:GetCaster():GetMaxHealth() / 100 * self:GetAbility():GetSpecialValueFor("current_health_pct"))
    local eidelon_base_movespeed = self:GetAbility():GetSpecialValueFor("eidelon_base_movespeed")
    local eidolon_magic_resist = self:GetAbility():GetSpecialValueFor("eidolon_magic_resist")
    local eidolon_armor = self:GetAbility():GetLevel() + 1
	self.parent:SetBaseDamageMin(damage)
	self.parent:SetBaseDamageMax(damage)
	self.parent:SetBaseMaxHealth(health)
	self.parent:SetMaxHealth(health)
	self.parent:SetHealth(health)
    self.parent:SetBaseMoveSpeed(eidelon_base_movespeed)
    self.parent:SetBaseMagicalResistanceValue(min(eidolon_magic_resist, 99.9))
    self.parent:SetPhysicalArmorBaseValue(eidolon_armor)
end

function modifier_enigma_demonic_conversion_lua_creep:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_enigma_demonic_conversion_lua_creep:GetModifierAttackSpeedBonus_Constant()
    return self.ability:GetSpecialValueFor("eidolon_bonus_attack_speed")
end

function modifier_enigma_demonic_conversion_lua_creep:GetModifierAttackRangeBonus()
    return 25 * (self.ability:GetLevel() - 1)
end

function modifier_enigma_demonic_conversion_lua_creep:CustomOnAttackLanded(data)
    if data.attacker == self:GetParent() then
        if self:GetAbility():bIsUpgraded() and RollPercentage(15) then
            data.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_stunned", {duration = 1 * (1 - data.target:GetStatusResistance())})
        end
    end
end