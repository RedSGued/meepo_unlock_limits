pudge_flesh_heap_lua = class({})

function pudge_flesh_heap_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "pudge_flesh_heap_30lvl"
    end
    return "pudge_flesh_heap"
end

function pudge_flesh_heap_lua:OnSpellStart()
	self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_pudge_flesh_heap_lua", {duration = self:GetSpecialValueFor("duration")})
end

function pudge_flesh_heap_lua:GetIntrinsicModifierName()
	if self:bIsUpgraded() then
		return "modifier_pudge_flesh_heap_lua_2"
	end
end

function pudge_flesh_heap_lua:OnUpgrade()
	self:RefreshIntrinsicModifier()
end

LinkLuaModifier("modifier_pudge_flesh_heap_lua", "heroes/pudge/pudge_flesh_heap_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_pudge_flesh_heap_lua_2", "heroes/pudge/pudge_flesh_heap_lua.lua", LUA_MODIFIER_MOTION_NONE)

modifier_pudge_flesh_heap_lua = class({})
--Classifications template
function modifier_pudge_flesh_heap_lua:IsHidden()
	return false
end

function modifier_pudge_flesh_heap_lua:IsDebuff()
	return false
end

function modifier_pudge_flesh_heap_lua:IsPurgable()
	return self:GetAbility():GetLevel() <= 30
end

function modifier_pudge_flesh_heap_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_pudge_flesh_heap_lua:IsStunDebuff()
	return false
end

function modifier_pudge_flesh_heap_lua:RemoveOnDeath()
	return true
end

function modifier_pudge_flesh_heap_lua:DestroyOnExpire()
	return true
end

modifier_pudge_flesh_heap_lua_2 = class({})
--Classifications template
function modifier_pudge_flesh_heap_lua_2:IsHidden()
	return false
end

function modifier_pudge_flesh_heap_lua_2:IsDebuff()
	return false
end

function modifier_pudge_flesh_heap_lua_2:IsPurgable()
	return not self:GetAbility():bIsUpgraded()
end

function modifier_pudge_flesh_heap_lua_2:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_pudge_flesh_heap_lua_2:IsStunDebuff()
	return false
end

function modifier_pudge_flesh_heap_lua_2:RemoveOnDeath()
	return not self:GetAbility():bIsUpgraded()
end

function modifier_pudge_flesh_heap_lua_2:DestroyOnExpire()
	return true
end

function modifier_pudge_flesh_heap_lua_2:OnCreated()
	if not IsServer() then
		return
	end
	self.damage_block = self:GetAbility():GetSpecialValueFor("damage_block")
	if self:GetParent():HasModifier("modifier_pudge_flesh_heap_lua") then
		self.damage_block = self.damage_block * 2
	end
end

function modifier_pudge_flesh_heap_lua_2:OnRefresh()
	self:OnCreated()
end

function modifier_pudge_flesh_heap_lua_2:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_TOTAL_CONSTANT_BLOCK
	}
end

function modifier_pudge_flesh_heap_lua_2:GetModifierTotal_ConstantBlock(kv)
    return self.damage_block
end

function modifier_pudge_flesh_heap_lua_2:GetEffectName()
	return "particles/units/heroes/hero_pudge/pudge_fleshheap_block_activation.vpcf"
end

function modifier_pudge_flesh_heap_lua_2:GetEffectAttachType()
	return PATTACH_POINT_FOLLOW
end

function modifier_pudge_flesh_heap_lua_2:GetStatusEffectName()
	return "particles/units/heroes/hero_pudge/pudge_fleshheap_status_effect.vpcf"
end

function modifier_pudge_flesh_heap_lua_2:StatusEffectPriority()
	return 10
end
