LinkLuaModifier("modifier_item_shopkeeper_sheepstick", "items/item_shopkeeper_sheepstick", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_shopkeeper_sheepstick_buff", "items/item_shopkeeper_sheepstick", LUA_MODIFIER_MOTION_NONE)

item_shopkeeper_sheepstick = class({})

function item_shopkeeper_sheepstick:GetIntrinsicModifierName()
    return "modifier_item_shopkeeper_sheepstick"
end

function item_shopkeeper_sheepstick:CastFilterResultTarget(target)
    if target == self:GetCaster() then
        return UF_FAIL_CUSTOM
    end
    local nResult = UnitFilter( target, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_CREEP_HERO, self:GetCaster():GetTeamNumber() )
    if nResult ~= UF_SUCCESS then
        return nResult
    end
    return UF_SUCCESS
end

function item_shopkeeper_sheepstick:GetCustomCastErrorTarget(target)
	if target == self:GetCaster() then
		return "#dota_hud_error_cant_cast_on_self"
	end
end

function item_shopkeeper_sheepstick:OnSpellStart()
    if not IsServer() then return end
    local sheep_duration = self:GetSpecialValueFor("sheep_duration")
    local target = self:GetCursorTarget()

    target:RemoveModifierByName("modifier_item_shopkeeper_sheepstick_buff")
    target:AddNewModifier(self:GetCaster(), self, "modifier_item_shopkeeper_sheepstick_buff", {duration = sheep_duration})

    target:EmitSound("DOTA_Item.Sheepstick.Activate")
    target:EmitSound("soundboard.greevil_laughs")
    local line_fx = ParticleManager:CreateParticle("particles/items_fx/generic_item_spell_caster.vpcf", PATTACH_POINT_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControlEnt(line_fx, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack1", Vector(0,0,0), true)
    ParticleManager:SetParticleControlEnt(line_fx, 1, target, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
    ParticleManager:SetParticleControl(line_fx, 2, Vector(8,0,0))
    ParticleManager:SetParticleControl(line_fx, 4, Vector(1,0,0))
    ParticleManager:ReleaseParticleIndex(line_fx)
end

modifier_item_shopkeeper_sheepstick = class({})
function modifier_item_shopkeeper_sheepstick:IsHidden() return true end
function modifier_item_shopkeeper_sheepstick:IsPurgable() return false end
function modifier_item_shopkeeper_sheepstick:IsPurgeException() return false end
function modifier_item_shopkeeper_sheepstick:GetTexture() return "item_sheepstick" end
function modifier_item_shopkeeper_sheepstick:RemoveOnDeath() return false end

function modifier_item_shopkeeper_sheepstick:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
    }
end

function modifier_item_shopkeeper_sheepstick:GetModifierBonusStats_Intellect()
    return self:GetAbility():GetSpecialValueFor("bonus_intellect")
end

function modifier_item_shopkeeper_sheepstick:GetModifierConstantManaRegen()
    return self:GetAbility():GetSpecialValueFor("bonus_mana_regen")
end

modifier_item_shopkeeper_sheepstick_buff = class({})
function modifier_item_shopkeeper_sheepstick_buff:IsPurgable() return false end
function modifier_item_shopkeeper_sheepstick_buff:GetTexture() return "item_shopkeeper_sheepstick" end

function modifier_item_shopkeeper_sheepstick_buff:OnCreated()
    self.sheep_movement_speed = self:GetAbility():GetSpecialValueFor("sheep_movement_speed")
    self.sheep_critical_damage = self:GetAbility():GetSpecialValueFor("sheep_critical_damage")
    self.sheep_bonus_health = self:GetAbility():GetSpecialValueFor("sheep_bonus_health")
    self.sheep_bonus_armor = self:GetAbility():GetSpecialValueFor("sheep_bonus_armor")
    
    if not IsServer() then return end

    self.original_scale = self:GetParent():GetModelScale()
    self:GetParent():SetModelScale(2)

    Timers:CreateTimer(FrameTime(), function()
        self:GetParent():StartGestureFadeWithSequenceSettings(ACT_DOTA_SPAWN)
        self:GetParent():CalculateStatBonus(true)
    end)

    local particle = ParticleManager:CreateParticle("amir4an/particles/shopkeeper/amir4anmods_shopkeeper_hex_target_flares_start.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, Vector(100, 0, 100))
    ParticleManager:SetParticleControl(particle, 27, Vector(0, 174, 255))
    ParticleManager:ReleaseParticleIndex(particle)

    local particle_hex = ParticleManager:CreateParticle("particles/items_fx/item_sheepstick.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(particle_hex, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(particle_hex)
end

function modifier_item_shopkeeper_sheepstick_buff:OnDestroy()
    if not IsServer() then return end
    self:GetParent():SetModelScale(self.original_scale)
end

function modifier_item_shopkeeper_sheepstick_buff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MODEL_CHANGE,
    }
end

function modifier_item_shopkeeper_sheepstick_buff:GetModifierMoveSpeedBonus_Constant()
    return self.sheep_movement_speed
end

function modifier_item_shopkeeper_sheepstick_buff:GetModifierPreAttack_CriticalStrike()
    return self.sheep_critical_damage
end

function modifier_item_shopkeeper_sheepstick_buff:GetModifierHealthBonus()
    return self.sheep_bonus_health
end

function modifier_item_shopkeeper_sheepstick_buff:GetModifierPhysicalArmorBonus()
    return self.sheep_bonus_armor
end

function modifier_item_shopkeeper_sheepstick_buff:GetModifierModelChange()
    return "models/creeps/mega_greevil/mega_greevil.vmdl"
end