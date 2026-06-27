LinkLuaModifier("modifier_item_shopkeeper_cheese", "items/item_shopkeeper_cheese", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_shopkeeper_cheese_debuff", "items/item_shopkeeper_cheese", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_shopkeeper_cheese_buff", "items/item_shopkeeper_cheese", LUA_MODIFIER_MOTION_NONE)

item_shopkeeper_cheese = class({})

function item_shopkeeper_cheese:GetIntrinsicModifierName()
    return "modifier_item_shopkeeper_cheese"
end

function item_shopkeeper_cheese:OnSpellStart()
    if not IsServer() then return end
    local hp_heal = self:GetSpecialValueFor("hp_heal")
    local mp_heal = self:GetSpecialValueFor("mp_heal")
    self:GetCaster():HealWithParams(hp_heal, self, false, true, self:GetCaster(), false)
    self:GetCaster():GiveMana(mp_heal)
    local duration = self:GetSpecialValueFor("duration")
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_item_shopkeeper_cheese_buff", {duration = duration})
    --self:GetCaster():EmitSound("Rune.Shield")
    self:GetCaster():EmitSound("DOTA_Item.Cheese.Activate")
    local modifier_shopkeeper_ability_4 = self:GetCaster():FindModifierByName("modifier_shopkeeper_ability_4")
    if modifier_shopkeeper_ability_4 then
        modifier_shopkeeper_ability_4:Destroy()
    end
end

modifier_item_shopkeeper_cheese = class({})
function modifier_item_shopkeeper_cheese:IsHidden() return true end
function modifier_item_shopkeeper_cheese:IsPurgable() return false end
function modifier_item_shopkeeper_cheese:IsPurgeException() return false end
function modifier_item_shopkeeper_cheese:RemoveOnDeath() return false end
function modifier_item_shopkeeper_cheese:IsAura() return true end
function modifier_item_shopkeeper_cheese:OnCreated()
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("particles/econ/events/fall_2021/radiance_owner_fall_2021.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    self:AddParticle(particle, false, false, -1, false, false)
end
function modifier_item_shopkeeper_cheese:GetModifierAura()
    return "modifier_item_shopkeeper_cheese_debuff"
end
function modifier_item_shopkeeper_cheese:GetAuraRadius()
    return self:GetAbility():GetSpecialValueFor("damage_radius")
end
function modifier_item_shopkeeper_cheese:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end
function modifier_item_shopkeeper_cheese:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end
function modifier_item_shopkeeper_cheese:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_NONE
end

modifier_item_shopkeeper_cheese_debuff = class({})
function modifier_item_shopkeeper_cheese_debuff:IsPurgable() return false end
function modifier_item_shopkeeper_cheese_debuff:GetTexture() return "item_shopkeeper_cheese" end
function modifier_item_shopkeeper_cheese_debuff:OnCreated()
    if not IsServer() then return end
    self.damage_fire = self:GetAbility():GetSpecialValueFor("damage_fire")
    local particle = ParticleManager:CreateParticle("particles/econ/events/fall_2021/radiance_fall_2021.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControl(particle, 1, self:GetCaster():GetAbsOrigin())
	self:AddParticle(particle, false, false, -1, false, false)
    self:StartIntervalThink(1)
end
function modifier_item_shopkeeper_cheese_debuff:OnIntervalThink()
    if not IsServer() then return end
    ApplyDamage({ attacker = self:GetCaster(), victim = self:GetParent(), damage = self.damage_fire, damage_type = DAMAGE_TYPE_MAGICAL, ability = self:GetAbility()})
end

modifier_item_shopkeeper_cheese_buff = class({})
function modifier_item_shopkeeper_cheese_buff:IsPurgable() return false end
function modifier_item_shopkeeper_cheese_buff:IsPurgeException() return false end
function modifier_item_shopkeeper_cheese_buff:GetTexture() return "item_shopkeeper_cheese" end
function modifier_item_shopkeeper_cheese_buff:OnCreated( kv )
	self.caster = self:GetCaster()
	self.parent = self:GetParent()
	if not IsServer() then return end
	self.barrier = self:GetParent():GetMaxHealth() / 100 * self:GetAbility():GetSpecialValueFor("shield")
	self.max_shield = self.barrier
	self.current_shield = self.barrier
	self:SetHasCustomTransmitterData( true )

    local particle = ParticleManager:CreateParticle("particles/shopkeeper_ambient_cheese.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(particle, 2, Vector(0, 152, 255))
    self:AddParticle(particle, false, false, -1, false, false)
end

function modifier_item_shopkeeper_cheese_buff:AddCustomTransmitterData()
	return
    {
		max_shield = self.max_shield,
		current_shield = self.current_shield
	}
end

function modifier_item_shopkeeper_cheese_buff:HandleCustomTransmitterData( data )
	self.max_shield = data.max_shield
	self.current_shield = data.current_shield
end

function modifier_item_shopkeeper_cheese_buff:DeclareFunctions()
	return
    {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT,
	}
end

function modifier_item_shopkeeper_cheese_buff:GetModifierIncomingDamageConstant( params )
	if not IsServer() then
		if params.report_max then
			return self.max_shield
		else
			return self.current_shield
		end
	end
	if params.damage >= self.current_shield then
        local shield_ref = -self.current_shield
		self:Destroy()
		return shield_ref
	else
		self.current_shield = self.current_shield-params.damage
		self:SendBuffRefreshToClients()
		return -params.damage
	end
end