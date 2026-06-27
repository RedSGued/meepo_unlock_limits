item_pipe_lua = class({})

function item_pipe_lua:GetIntrinsicModifierName()
    return "modifier_item_pipe_lua"
end

function item_pipe_lua:OnSpellStart()
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetSpecialValueFor("barrier_radius"), DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    self:GetCaster():EmitSound("DOTA_Item.Pipe.Activate")
    for _, unit in pairs(units) do
        unit:AddNewModifier(self:GetCaster(), self, "modifier_item_pipe_barrier_lua", {duration = self:GetSpecialValueFor("barrier_duration")})
    end
end

modifier_item_pipe_lua = class({})

LinkLuaModifier("modifier_item_pipe_lua", "items/item_pipe_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_pipe_aura_lua", "items/item_pipe_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_pipe_barrier_lua", "items/item_pipe_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_pipe_lua:IsHidden()
    return true
end

function modifier_item_pipe_lua:IsDebuff()
    return false
end

function modifier_item_pipe_lua:IsPurgable()
    return false
end

function modifier_item_pipe_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_pipe_lua:IsStunDebuff()
    return false
end

function modifier_item_pipe_lua:RemoveOnDeath()
    return false
end

function modifier_item_pipe_lua:DestroyOnExpire()
    return false
end

function modifier_item_pipe_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_pipe_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end

function modifier_item_pipe_lua:GetModifierConstantHealthRegen()
    return self:GetAbility():GetSpecialValueFor("health_regen")
end

function modifier_item_pipe_lua:GetModifierMagicalResistanceBonus()
    return self:GetAbility():GetSpecialValueFor("magic_resistance")
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_item_pipe_lua:IsAura()
    return not self:GetParent():IsIllusion()
end

function modifier_item_pipe_lua:GetModifierAura()
    return "modifier_item_pipe_aura_lua"
end

function modifier_item_pipe_lua:GetAuraRadius()
    return self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_item_pipe_lua:GetAuraDuration()
    return 0.5
end

function modifier_item_pipe_lua:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_item_pipe_lua:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_item_pipe_lua:GetAuraSearchFlags()
    return 0
end

modifier_item_pipe_aura_lua = class({})
--Classifications template
function modifier_item_pipe_aura_lua:IsHidden()
    return false
end

function modifier_item_pipe_aura_lua:IsDebuff()
    return false
end

function modifier_item_pipe_aura_lua:IsPurgable()
    return false
end

function modifier_item_pipe_aura_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_pipe_aura_lua:IsStunDebuff()
    return false
end

function modifier_item_pipe_aura_lua:RemoveOnDeath()
    return true
end

function modifier_item_pipe_aura_lua:DestroyOnExpire()
    return true
end

function modifier_item_pipe_aura_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_pipe_aura_lua:OnCreated()
    if not IsServer() then
        return
    end
    self:OnIntervalThink()
    self:StartIntervalThink(FrameTime())
end

function modifier_item_pipe_aura_lua:OnIntervalThink()
    local c = self:GetCaster():GetCountItemsInInventoryAndBackpack(self:GetAbility())
    if c > 1 then
        self:SetStackCount(c)
    else
        self:SetStackCount(0)
    end
end

function modifier_item_pipe_aura_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end

function modifier_item_pipe_aura_lua:GetModifierConstantHealthRegen()
    return self:GetAbility():GetSpecialValueFor("aura_health_regen") * math.max(self:GetStackCount(), 1)
end

function modifier_item_pipe_aura_lua:GetModifierMagicalResistanceBonus()
    return self:GetAbility():GetSpecialValueFor("magic_resistance_aura") * math.max(self:GetStackCount(), 1)
end

modifier_item_pipe_barrier_lua = class({})
--Classifications template
function modifier_item_pipe_barrier_lua:IsHidden()
    return false
end

function modifier_item_pipe_barrier_lua:IsDebuff()
    return false
end

function modifier_item_pipe_barrier_lua:IsPurgable()
    return true
end

function modifier_item_pipe_barrier_lua:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_item_pipe_barrier_lua:IsStunDebuff()
    return false
end

function modifier_item_pipe_barrier_lua:RemoveOnDeath()
    return true
end

function modifier_item_pipe_barrier_lua:DestroyOnExpire()
    return true
end

function modifier_item_pipe_barrier_lua:OnCreated()
    if not IsServer() then
        return
    end
	local target = self:GetParent()
	local radius = target:GetModelRadius() * 2
	local nfx = ParticleManager:CreateParticle("particles/items2_fx/pipe_of_insight.vpcf", PATTACH_CUSTOMORIGIN_FOLLOW, self:GetCaster())
	ParticleManager:SetParticleControlEnt(nfx, 0, target, PATTACH_ABSORIGIN_FOLLOW, "", Vector(0,0,0), true)
	ParticleManager:SetParticleControlEnt(nfx, 1, target, PATTACH_OVERHEAD_FOLLOW, "", Vector(0,0,0), true)
	ParticleManager:SetParticleControl(nfx, 2, Vector(radius, 0, 0))
	self:AddParticle(nfx, false, false, -1, false, false)
    self.barrier_max = self:GetAbility():GetSpecialValueFor("barrier_block")
    self.barrier_block = self:GetAbility():GetSpecialValueFor("barrier_block")
    self:SetHasCustomTransmitterData( true )
    self:SendBuffRefreshToClients()
end

function modifier_item_pipe_barrier_lua:AddCustomTransmitterData()
    return {
        barrier_max = self.barrier_max,
        barrier_block = self.barrier_block,
    }
end

function modifier_item_pipe_barrier_lua:HandleCustomTransmitterData( data )
    self.barrier_max = data.barrier_max
    self.barrier_block = data.barrier_block
end

function modifier_item_pipe_barrier_lua:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_pipe_barrier_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_SPELL_DAMAGE_CONSTANT
	}
end

function modifier_item_pipe_barrier_lua:GetModifierIncomingSpellDamageConstant(keys)
	if IsClient() then
		if keys.report_max then
			return self.barrier_max
		else
			return self.barrier_block
		end
	end
	if keys.damage_type == DAMAGE_TYPE_MAGICAL then
		if keys.original_damage >= self.barrier_block then
			self:Destroy()
            return self.barrier_block * (-1)
		else
			self.barrier_block = self.barrier_block - keys.original_damage
            self:SendBuffRefreshToClients()
			return keys.original_damage * (-1)
		end
	end
end