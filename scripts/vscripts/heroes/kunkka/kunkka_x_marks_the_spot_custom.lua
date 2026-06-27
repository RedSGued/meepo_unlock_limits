LinkLuaModifier("modifier_kunkka_x_marks_the_spot_custom_debuff", "heroes/kunkka/kunkka_x_marks_the_spot_custom", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kunkka_x_marks_the_spot_custom_buff", "heroes/kunkka/kunkka_x_marks_the_spot_custom", LUA_MODIFIER_MOTION_NONE)

kunkka_x_marks_the_spot_custom = class({})

function kunkka_x_marks_the_spot_custom:Precache(context)
    PrecacheResource( "particle", "particles/units/heroes/hero_kunkka/kunkka_spell_x_spot.vpcf", context )
end

function kunkka_x_marks_the_spot_custom:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "kunkka_x_marks_the_spot_30lvl"
    end
    return "kunkka_x_marks_the_spot"
end

function kunkka_x_marks_the_spot_custom:OnSpellStart()
    if not IsServer() then return end
    local target = self:GetCursorTarget()
    local duration = self:GetSpecialValueFor("allied_duration")
    local fow_range = self:GetSpecialValueFor("fow_range")
    local fow_duration = self:GetSpecialValueFor("fow_duration")
    if target:GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
        if target:TriggerSpellAbsorb(self) then return end
        duration = self:GetSpecialValueFor("duration")
    end
    target:EmitSound("Ability.XMarksTheSpot.Target")
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_kunkka_x_marks_the_spot_custom_buff", {})
    target:AddNewModifier(self:GetCaster(), self, "modifier_kunkka_x_marks_the_spot_custom_debuff", {duration = duration * (1-target:GetStatusResistance())})
    AddFOWViewer(self:GetCaster():GetTeamNumber(), target:GetAbsOrigin(), fow_range, fow_duration, true)
end

kunkka_return_custom = class({})

function kunkka_return_custom:OnSpellStart()
    if not IsServer() then return end
    local targets = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, FIND_UNITS_EVERYWHERE, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS + DOTA_UNIT_TARGET_FLAG_DEAD + DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false)
    for _,target in pairs(targets) do
        if target:HasModifier("modifier_kunkka_x_marks_the_spot_custom_debuff") then
            local modifiers = target:FindAllModifiersByName("modifier_kunkka_x_marks_the_spot_custom_debuff")
            for _, modifier in pairs( modifiers ) do
                if modifier:GetCaster() == self:GetCaster() and not modifier:IsNull() then
                    modifier:Destroy()
                end
            end
        end
    end
    for _, modifier in pairs( self:GetCaster():FindAllModifiersByName("modifier_kunkka_x_marks_the_spot_custom_buff") ) do
        if not modifier:IsNull() then
            modifier:Destroy()
        end
    end
end

modifier_kunkka_x_marks_the_spot_custom_buff = class({})
function modifier_kunkka_x_marks_the_spot_custom_buff:IsHidden() return true end
function modifier_kunkka_x_marks_the_spot_custom_buff:IsPurgable() return false end
function modifier_kunkka_x_marks_the_spot_custom_buff:RemoveOnDeath() return false end
function modifier_kunkka_x_marks_the_spot_custom_buff:OnCreated()
    if not IsServer() then return end
    self:GetParent():SwapAbilities("kunkka_x_marks_the_spot_custom", "kunkka_return_custom", false, true)
    self:StartIntervalThink(FrameTime())
end
function modifier_kunkka_x_marks_the_spot_custom_buff:OnIntervalThink()
    if not IsServer() then return end
    local targets = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, FIND_UNITS_EVERYWHERE, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS + DOTA_UNIT_TARGET_FLAG_DEAD + DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false)
    local has_targets = false
    for _,target in pairs(targets) do
        if target:HasModifier("modifier_kunkka_x_marks_the_spot_custom_debuff") then
            local modifiers = target:FindAllModifiersByName("modifier_kunkka_x_marks_the_spot_custom_debuff")
            for _, modifier in pairs( modifiers ) do
                if modifier:GetCaster() == self:GetCaster() and not modifier:IsNull() then
                    has_targets = true
                end
            end
        end
    end
    if not has_targets then
        self:Destroy()
    end
end
function modifier_kunkka_x_marks_the_spot_custom_buff:OnDestroy()
    if not IsServer() then return end
    self:GetParent():SwapAbilities("kunkka_return_custom", "kunkka_x_marks_the_spot_custom", false, true)
end
function modifier_kunkka_x_marks_the_spot_custom_buff:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

modifier_kunkka_x_marks_the_spot_custom_debuff = class({})
function modifier_kunkka_x_marks_the_spot_custom_debuff:IsPurgable() return false end
function modifier_kunkka_x_marks_the_spot_custom_debuff:IsDebuff()
    if self:GetCaster():GetTeamNumber() ~= self:GetParent():GetTeamNumber() then
        return true
    end
    return false
end
function modifier_kunkka_x_marks_the_spot_custom_debuff:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end
function modifier_kunkka_x_marks_the_spot_custom_debuff:OnCreated( params )
    if not IsServer() then return end
    self.position = self:GetParent():GetAbsOrigin()
    self.origin = self:GetParent():GetAbsOrigin()
    self:GetParent():EmitSound("Ability.XMark.Target_Movement")
    self.x_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_kunkka/kunkka_spell_x_spot.vpcf", PATTACH_CUSTOMORIGIN, self:GetCaster())
    ParticleManager:SetParticleControlEnt(self.x_pfx, 0, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(self.x_pfx, 1, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    self:AddParticle(self.x_pfx, false, false, -1, false, false)
end
function modifier_kunkka_x_marks_the_spot_custom_debuff:OnDestroy( params )
    if not IsServer() then return end
    self:GetParent():StopSound("Ability.XMark.Target_Movement")
    self:GetParent():EmitSound("Ability.XMarksTheSpot.Return")

    local rum_allies_radius = self:GetAbility():GetSpecialValueFor("rum_allies_radius")
    if rum_allies_radius and rum_allies_radius > 0 then
        local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, rum_allies_radius, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 0, false)
        for _, unit in pairs(units) do
            unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_kunkka_ghost_ship_damage_absorb", {duration = self:GetAbility():GetSpecialValueFor("buff_duration")})
        end
    end

    if self:GetCaster():GetTeamNumber() == self:GetParent():GetTeamNumber() then
        if self:GetAbility():bIsUpgraded() then
            local heal = self:GetParent():GetMaxHealth() / 100 * self:GetAbility():GetSpecialValueFor("heal_pct_30lvl")
            self:GetParent():HealWithParams(heal, self:GetAbility(), false, true, self:GetParent(), false)
            local particle = ParticleManager:CreateParticle("particles/kunkka_heal.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
            ParticleManager:ReleaseParticleIndex(particle)
        end
    end

    if self:GetParent():GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
        if self:GetParent():IsMagicImmune() then return end
        if self:GetParent():IsDebuffImmune() then return end
        if self:GetParent():IsInvulnerable() then return end
    end

    self:GetParent():Stop()
    FindClearSpaceForUnit(self:GetParent(), self.position, true)
end
function modifier_kunkka_x_marks_the_spot_custom_debuff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
    }
end
function modifier_kunkka_x_marks_the_spot_custom_debuff:GetModifierMoveSpeedBonus_Percentage()
    if self:GetCaster():GetTeamNumber() ~= self:GetParent():GetTeamNumber() then
        return -self:GetAbility():GetSpecialValueFor("ally_ms")
    end
    return self:GetAbility():GetSpecialValueFor("ally_ms")
end

function modifier_kunkka_x_marks_the_spot_custom_debuff:GetModifierMoveSpeedBonus_Constant()
    if self:GetCaster():GetTeamNumber() == self:GetParent():GetTeamNumber() then
        if self:GetAbility():bIsUpgraded() then
            return self:GetAbility():GetSpecialValueFor("additive_movespeed_30lvl")
        end
    end
end
function modifier_kunkka_x_marks_the_spot_custom_debuff:CheckState()
    if self:GetCaster():GetTeamNumber() == self:GetParent():GetTeamNumber() then
        if self:GetAbility():bIsUpgraded() then
            return
            {
                [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
            }
        end
    end
end
function modifier_kunkka_x_marks_the_spot_custom_debuff:GetModifierIncomingDamage_Percentage()
    if self:GetCaster():GetTeamNumber() == self:GetParent():GetTeamNumber() then
        if self:GetAbility():bIsUpgraded() then
            return -self:GetAbility():GetSpecialValueFor("damage_resist_30lvl")
        end
    end
end