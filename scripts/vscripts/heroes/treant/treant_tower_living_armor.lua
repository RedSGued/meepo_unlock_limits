LinkLuaModifier("modifier_treant_tower_living_armor", "heroes/treant/treant_tower_living_armor", LUA_MODIFIER_MOTION_NONE)

treant_tower_living_armor = class({})

function treant_tower_living_armor:OnSpellStart()
    if not IsServer() then return end
    local target = self:GetCursorTarget()
    local duration = self:GetSpecialValueFor("duration")
    self:GetCaster():EmitSound("Hero_Treant.LivingArmor.Cast")
    target:AddNewModifier(self:GetCaster(), self, "modifier_treant_tower_living_armor", {duration = duration, caster_index = self:GetCaster():entindex()})
    target:EmitSound("Hero_Treant.LivingArmor.Target")
end

modifier_treant_tower_living_armor = class({})

function modifier_treant_tower_living_armor:OnCreated(params)
    self.bonus_armor = self:GetAbility():GetSpecialValueFor("bonus_armor")
    self.bonus_evasion = self:GetAbility():GetSpecialValueFor("bonus_evasion")
    if not IsServer() then return end

    self:IncrementStackCount()
    self.casters_list = {}
    self.casters_list[params.caster_index] = true

    self.particle = ParticleManager:CreateParticle("particles/particles/treant_flesh_heap.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(self.particle, 5, Vector(self:GetStackCount(), 0, 0))
    self:AddParticle(self.particle, false, false, -1, false, false)
end

function modifier_treant_tower_living_armor:OnRefresh(params)
    if not IsServer() then return end
    if not self.casters_list[params.caster_index] or IsInToolsMode() then
        self:IncrementStackCount()
        self.casters_list[params.caster_index] = true
        if self.particle then
            ParticleManager:DestroyParticle(self.particle, true)
            ParticleManager:ReleaseParticleIndex(self.particle)
        end
        self.particle = ParticleManager:CreateParticle("particles/particles/treant_flesh_heap.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
        ParticleManager:SetParticleControl(self.particle, 5, Vector(self:GetStackCount(), 0, 0))
        self:AddParticle(self.particle, false, false, -1, false, false)
    end
end

function modifier_treant_tower_living_armor:DeclareFunctions()
	return 
    {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_EVASION_CONSTANT,
	}
end

function modifier_treant_tower_living_armor:GetModifierPhysicalArmorBonus()
	return self.bonus_armor * self:GetStackCount()
end

function modifier_treant_tower_living_armor:GetModifierEvasion_Constant()
	return self.bonus_evasion * self:GetStackCount()
end