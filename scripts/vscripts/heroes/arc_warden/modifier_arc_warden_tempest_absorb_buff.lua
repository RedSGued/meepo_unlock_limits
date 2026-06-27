modifier_arc_warden_tempest_absorb_buff = modifier_arc_warden_tempest_absorb_buff or class({})
function modifier_arc_warden_tempest_absorb_buff:IsPurgable() return false end
function modifier_arc_warden_tempest_absorb_buff:IsPurgeException() return false end
function modifier_arc_warden_tempest_absorb_buff:RemoveOnDeath() return true end
function modifier_arc_warden_tempest_absorb_buff:IsHidden() return false end

function modifier_arc_warden_tempest_absorb_buff:OnCreated(data)
    if not IsServer() then return end
    local parent = self:GetParent()
    parent:EmitSound("Hero_ArcWarden.Absorb.End")
    local tempest = self:GetParent():GetTempest()
    local charge_rune_particle = ParticleManager:CreateParticle("particles/arc_warden_absorb/charge_rune.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    self:AddParticle(charge_rune_particle, false, false, -1, false, false)
    self.agility = tempest:GetBaseAgility() * 0.75
    self.strength = tempest:GetBaseStrength() * 0.75
    self.intellect = tempest:GetBaseIntellect() * 0.75
    -- self:GetParent():SetModel("models/arc_warden/hero/arc_warden_mixed.vmdl")
    -- self:GetParent():SetOriginalModel("models/arc_warden/hero/arc_warden_mixed.vmdl")
    local items = {}
    local item_names = {}
    self.item_mods = {}
    for i = 0, 5 do 
        local item = tempest:GetItemInSlot(i)
        if item then
            table.insert( items, item )
            item_names["item" .. tostring(i)] = item:GetAbilityName()
        else
            item_names["item" .. tostring(i)] = ""
        end
    end
    for _, item in pairs(items) do
        local mod_name = item:GetIntrinsicModifierName()
        local mod
        if mod_name then
            mod = parent:AddNewModifier(parent, item, mod_name, {})
        end
        table.insert(self.item_mods, mod)
    end
    parent:CalculateStatBonus(true)
    self:SetHasCustomTransmitterData(true)
    self:SendBuffRefreshToClients()
    CustomGameEventManager:Send_ServerToAllClients("event_create_second_invent", item_names)
end

function modifier_arc_warden_tempest_absorb_buff:AddCustomTransmitterData() 
    return 
    {
        agility = self.agility,
        strength = self.strength,
        intellect = self.intellect
    }
end
    
function modifier_arc_warden_tempest_absorb_buff:HandleCustomTransmitterData(data)
    self.agility = data.agility    
    self.strength = data.strength
    self.intellect = data.intellect
end


function modifier_arc_warden_tempest_absorb_buff:GetRangeParticle()
    for _, modifier in pairs(self:GetParent():FindAllModifiers()) do
        if modifier.GetModifierProjectileName then
            local projectile = modifier:GetModifierProjectileName()
            if projectile then return projectile end
        end
    end
    return self:GetParent():GetRangedProjectileName()
end

function modifier_arc_warden_tempest_absorb_buff:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_MAX_ATTACK_RANGE,
        -- MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
        MODIFIER_EVENT_ON_ATTACK,
        MODIFIER_PROPERTY_MODEL_CHANGE,
        MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE
    }
end

function modifier_arc_warden_tempest_absorb_buff:GetPriority()
    return MODIFIER_PRIORITY_SUPER_ULTRA 
end

function modifier_arc_warden_tempest_absorb_buff:AttackTarget(target)
    local attacker = self:GetParent()
    local projectile = ProjectileManager:CreateTrackingProjectile({
        EffectName = self:GetRangeParticle(),
        Ability = self:GetAbility(),
        Source = attacker,
        Target = target,
        iMoveSpeed = attacker:GetProjectileSpeed(),
        bIsAttack = true,
        bDodgeable = true,
        iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_2,
    })
end

function modifier_arc_warden_tempest_absorb_buff:OnAttack(event)
    if event.no_attack_cooldown then return end
    local attacker = event.attacker
    local target = event.target
    if attacker ~= self:GetParent() then return end
    local mod = self
    Timers:CreateTimer(0.2, function()
        if not mod then return end
        if not target or target:IsNull() then return end
        if not attacker or attacker:IsNull() then return end
        mod:AttackTarget(target)
    end)
end

function modifier_arc_warden_tempest_absorb_buff:GetModifierMoveSpeedBonus_Constant()
    return self:GetCaster():GetBaseMoveSpeed()  * 0.75
end

function modifier_arc_warden_tempest_absorb_buff:GetModifierMaxAttackRange()
    return 450
end

function modifier_arc_warden_tempest_absorb_buff:GetModifierBonusStats_Agility()
    return self.agility * 0.75
end

function modifier_arc_warden_tempest_absorb_buff:GetModifierBonusStats_Strength()
    return self.strength * 0.75
end

function modifier_arc_warden_tempest_absorb_buff:GetModifierBonusStats_Intellect()
    return self.intellect * 0.75
end

function modifier_arc_warden_tempest_absorb_buff:GetModifierDamageOutgoing_Percentage(data)
    if data and data.damage_category == DOTA_DAMAGE_CATEGORY_ATTACK then
        return -50
    end
end

function modifier_arc_warden_tempest_absorb_buff:GetModifierModelChange()
	return "models/arc_warden/hero/arc_warden_mixed.vmdl"
end

function modifier_arc_warden_tempest_absorb_buff:OnDestroy()
    if not IsServer() then return end
    for _, mod in pairs(self.item_mods) do
        if mod and not mod:IsNull() then
            mod:Destroy()
        end
    end
    self:GetParent():EmitSound("Hero_ArcWarden.Absorb.End")
    self:GetCaster():SwapAbilities("arc_warden_tempest_absorb", "arc_warden_tempest_disabsorb", true, false)
    CustomGameEventManager:Send_ServerToAllClients("event_discard_second_invent", {})

    local tempest_abi = self:GetCaster():FindAbilityByName('arc_warden_tempest_double_lua')
    if tempest_abi then
        tempest_abi:SetActivated(true)
    end
end