LinkLuaModifier("modifier_ability_map_edge_boss_hand_grab_enemy_debuff", "abilities/units/map_edge_boss/ability_map_edge_boss_hand_grab_enemy", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ability_map_edge_boss_hand_grab_enemy_buff", "abilities/units/map_edge_boss/ability_map_edge_boss_hand_grab_enemy", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ability_map_edge_boss_ahnd_grab_enemy_unselect", "abilities/units/map_edge_boss/ability_map_edge_boss_hand_grab_enemy", LUA_MODIFIER_MOTION_NONE)

ability_map_edge_boss_hand_grab_enemy = class({})

function ability_map_edge_boss_hand_grab_enemy:OnSpellStart()
    if not IsServer() then return end
    local target = self:GetCursorTarget()
    if target:HasModifier("modifier_treant_long_root_custom") then return end
    target:AddNewModifier(self:GetCaster(), self, "modifier_ability_map_edge_boss_hand_grab_enemy_debuff", {duration = 20})
end

function ability_map_edge_boss_hand_grab_enemy:OnSpellStart()
    return "modifier_ability_map_edge_boss_ahnd_grab_enemy_unselect"
end

modifier_ability_map_edge_boss_hand_grab_enemy_debuff = class({})
function modifier_ability_map_edge_boss_hand_grab_enemy_debuff:IsPurgable() return false end
function modifier_ability_map_edge_boss_hand_grab_enemy_debuff:IsPurgeException() return false end
function modifier_ability_map_edge_boss_hand_grab_enemy_debuff:RemoveOnDeath() return true end
function modifier_ability_map_edge_boss_hand_grab_enemy_debuff:GetAttributes() return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_ability_map_edge_boss_hand_grab_enemy_debuff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
        MODIFIER_PROPERTY_MODEL_SCALE,
    }
end

function modifier_ability_map_edge_boss_hand_grab_enemy_debuff:GetModifierModelScale()
    return -20
end

function modifier_ability_map_edge_boss_hand_grab_enemy_debuff:CheckState()
    return
    {
        [MODIFIER_STATE_STUNNED] = true and IsServer(),
        -- [MODIFIER_STATE_OUT_OF_GAME] = true,
        [MODIFIER_STATE_UNTARGETABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
    }
end

function modifier_ability_map_edge_boss_hand_grab_enemy_debuff:GetOverrideAnimation( params )
    return ACT_DOTA_FLAIL
end

function modifier_ability_map_edge_boss_hand_grab_enemy_debuff:OnCreated()
    if not IsServer() then return end
    self:GetParent():InterruptMotionControllers( true )
    self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_ability_map_edge_boss_hand_grab_enemy_buff", {target = self:GetParent():entindex()})
    self:StartIntervalThink(FrameTime())
    local attach_name = "attach_center"
    self:GetParent():FollowEntityMerge(self:GetCaster(), attach_name)
end

function modifier_ability_map_edge_boss_hand_grab_enemy_debuff:OnDestroy()
    if not IsServer() then return end
    self:GetParent():SetForwardVector(Vector(1,1,0))
    self:GetParent():FollowEntityMerge(nil, "")
    self:GetCaster():RemoveModifierByName("modifier_ability_map_edge_boss_hand_grab_enemy_buff")
end

function modifier_ability_map_edge_boss_hand_grab_enemy_debuff:OnIntervalThink()
    if not IsServer() then return end
    if self:GetCaster():HasModifier("modifier_fort_treant_hand_dead") then
        self:Destroy()
    end
end

modifier_ability_map_edge_boss_hand_grab_enemy_buff = class({})
function modifier_ability_map_edge_boss_hand_grab_enemy_buff:IsHidden() return true end
function modifier_ability_map_edge_boss_hand_grab_enemy_buff:IsPurgable() return false end
function modifier_ability_map_edge_boss_hand_grab_enemy_buff:IsPurgeException() return false end

function modifier_ability_map_edge_boss_hand_grab_enemy_buff:OnCreated(params)
    if not IsServer() then return end
    self.target = EntIndexToHScript(params.target)
    self:GetAbility():SetActivated(false)
    local treant_hand_shake_enemy = self:GetCaster():FindAbilityByName("treant_hand_shake_enemy")
    if treant_hand_shake_enemy then
        treant_hand_shake_enemy:SetActivated(true)
    end
    local treant_hand_toss_enemy = self:GetCaster():FindAbilityByName("treant_hand_toss_enemy")
    if treant_hand_toss_enemy then
        treant_hand_toss_enemy:SetActivated(true)
        treant_hand_toss_enemy:StartCooldown(2) 
    end
    local treant_hand_smash = self:GetCaster():FindAbilityByName("treant_hand_smash")
    if treant_hand_smash then
        treant_hand_smash:SetActivated(false)
    end
    self:StartIntervalThink(2)
end

function modifier_ability_map_edge_boss_hand_grab_enemy_buff:OnIntervalThink()
    if not IsServer() then return end
    -- local original_forward = self:GetParent().original_forward
    -- local point = self:GetCaster():GetAbsOrigin() + original_forward * 100
    -- self:GetParent():FaceTowards(point)
    self:StartIntervalThink(-1)
end

function modifier_ability_map_edge_boss_hand_grab_enemy_buff:OnDestroy()
    if not IsServer() then return end
    self:GetAbility():SetActivated(true)
    local treant_hand_shake_enemy = self:GetCaster():FindAbilityByName("treant_hand_shake_enemy")
    if treant_hand_shake_enemy then
        treant_hand_shake_enemy:SetActivated(false)
    end
    local treant_hand_toss_enemy = self:GetCaster():FindAbilityByName("treant_hand_toss_enemy")
    if treant_hand_toss_enemy then
        treant_hand_toss_enemy:SetActivated(false)
    end
    local treant_hand_smash = self:GetCaster():FindAbilityByName("treant_hand_smash")
    if treant_hand_smash then
        treant_hand_smash:SetActivated(true)
    end
end

function modifier_ability_map_edge_boss_hand_grab_enemy_buff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
    }
end

function modifier_ability_map_edge_boss_hand_grab_enemy_buff:GetActivityTranslationModifiers()
    return "grab_hero"
end

modifier_ability_map_edge_boss_ahnd_grab_enemy_unselect = class({})
function modifier_ability_map_edge_boss_ahnd_grab_enemy_unselect:IsHidden() return true end
function modifier_ability_map_edge_boss_ahnd_grab_enemy_unselect:IsDebuff() return false end
function modifier_ability_map_edge_boss_ahnd_grab_enemy_unselect:IsPurgable() return false end
function modifier_ability_map_edge_boss_ahnd_grab_enemy_unselect:IsPurgeException() return false end
function modifier_ability_map_edge_boss_ahnd_grab_enemy_unselect:IsStunDebuff() return false end
function modifier_ability_map_edge_boss_ahnd_grab_enemy_unselect:RemoveOnDeath() return false end
function modifier_ability_map_edge_boss_ahnd_grab_enemy_unselect:DestroyOnExpire() return false end

function modifier_ability_map_edge_boss_ahnd_grab_enemy_unselect:CheckState()
    return {
        [MODIFIER_STATE_UNSELECTABLE] = true
    }
end