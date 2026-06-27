LinkLuaModifier("modifier_fymryn_ability_3", "heroes/fymryn/fymryn_ability_3", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_fymryn_ability_3_debuff", "heroes/fymryn/fymryn_ability_3", LUA_MODIFIER_MOTION_NONE)

fymryn_ability_3 = class({})

function fymryn_ability_3:Precache(context)
    PrecacheResource( "particle", 'particles/fymryn_test_stack.vpcf', context )
    PrecacheResource( "particle", 'particles/sxssss/refresh_cd.vpcf', context )
    PrecacheResource( "particle", 'particles/fymryn/passive_aoe_flash.vpcf', context )
end

function fymryn_ability_3:GetIntrinsicModifierName()
    return "modifier_fymryn_ability_3"
end

modifier_fymryn_ability_3 = class({})
function modifier_fymryn_ability_3:IsHidden() return true end
function modifier_fymryn_ability_3:IsPurgable() return false end
function modifier_fymryn_ability_3:IsPurgeException() return false end
function modifier_fymryn_ability_3:RemoveOnDeath() return false end

function modifier_fymryn_ability_3:OnCreated()
    if not IsServer() then return end
    self.attacks = self:GetAbility():GetSpecialValueFor("attacks")
    self.cooldown_reduction = self:GetAbility():GetSpecialValueFor("cooldown_reduction")
end

function modifier_fymryn_ability_3:OnRefresh()
    if not IsServer() then return end
    self.attacks = self:GetAbility():GetSpecialValueFor("attacks")
    self.cooldown_reduction = self:GetAbility():GetSpecialValueFor("cooldown_reduction")
end

function modifier_fymryn_ability_3:DeclareFunctions()
    return
    {
        -- MODIFIER_EVENT_ON_ATTACK_LANDED,
        -- MODIFIER_EVENT_ON_ATTACK_START,
        -- MODIFIER_EVENT_ON_ATTACK_CANCELLED,
        -- MODIFIER_EVENT_ON_ATTACK_FAIL,
    }
end

function modifier_fymryn_ability_3:CustomOnAttackStart(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end
    if self:GetAbility():GetLevel() <= 0 then return end
    local target = params.target
    local max_stacks = self:GetAbility():GetSpecialValueFor("attacks_hero")
    local modifier_fymryn_ability_3_debuff = self:GetParent():FindModifierByName("modifier_fymryn_ability_3_debuff")
    if modifier_fymryn_ability_3_debuff then
        if modifier_fymryn_ability_3_debuff:GetStackCount()+1 >= max_stacks then
            self:GetParent():RemoveGesture(ACT_DOTA_ATTACK_EVENT)
            self:GetParent():StartGestureWithPlaybackRate(ACT_DOTA_ATTACK_EVENT, self:GetParent():GetAttackSpeed(false))
        end
    end
end

function modifier_fymryn_ability_3:CustomOnAttackLanded(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end
    if params.target == self:GetParent() then return end
    if params.target:IsBuilding() then return end
    if params.attacker:IsIllusion() then return end
    local caster = self:GetCaster()
    local caster_original = self:GetCaster()
    if caster:HasModifier("modifier_fymryn_ability_4_illusion_active") then
        local modifier_fymryn_ability_4_illusion_active = self:GetParent():FindModifierByName("modifier_fymryn_ability_4_illusion_active")
        if modifier_fymryn_ability_4_illusion_active then
            caster_original = modifier_fymryn_ability_4_illusion_active:GetCaster()
        end
    end
    if self:GetAbility():GetLevel() <= 0 then return end
    local duration = self:GetAbility():GetSpecialValueFor("duration")
    caster_original:AddNewModifier(caster_original, self:GetAbility(), "modifier_fymryn_ability_3_debuff", {duration = duration, target = params.target:entindex()})
end

function modifier_fymryn_ability_3:CustomOnTakeDamage(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end
    if self:GetAbility():GetSpecialValueFor("proc_from_targets") == 0 then return end
    if not params.unit then return end
    if params.damage_category ~= DOTA_DAMAGE_CATEGORY_SPELL  then return end
    if params.inflictor and not params.inflictor:IsItem() then return end
    if params.unit:IsBuilding() then return end
    if params.attacker:IsIllusion() then return end
    local caster = self:GetCaster()
    local caster_original = self:GetCaster()
    if caster:HasModifier("modifier_fymryn_ability_4_illusion_active") then
        local modifier_fymryn_ability_4_illusion_active = self:GetParent():FindModifierByName("modifier_fymryn_ability_4_illusion_active")
        if modifier_fymryn_ability_4_illusion_active then
            caster_original = modifier_fymryn_ability_4_illusion_active:GetCaster()
        end
    end
    if self:GetAbility():GetLevel() <= 0 then return end
    local duration = self:GetAbility():GetSpecialValueFor("duration")
    caster_original:AddNewModifier(caster_original, self:GetAbility(), "modifier_fymryn_ability_3_debuff", {duration = duration, target = params.unit:entindex()})
end

function modifier_fymryn_ability_3:CooldownReduction(target)
    if not IsServer() then return end
    for i=0,12 do
        local ability = target:GetAbilityByIndex(i)
        if ability and not ability:IsCooldownReady() and ability:GetAbilityName() ~= "fymryn_ability_4" then
            local cooldown = ability:GetCooldownTimeRemaining()
            if cooldown - self.cooldown_reduction <= 0 then
                ability:EndCooldown()
            else
                ability:EndCooldown()
                ability:StartCooldown(cooldown - self.cooldown_reduction)
            end
        end
    end
    for i=0,16 do
        local item = target:GetItemInSlot(i)
        if item and not item:IsCooldownReady() then
            local cooldown = item:GetCooldownTimeRemaining()
            if cooldown - self.cooldown_reduction <= 0 then
                item:EndCooldown()
            else
                item:EndCooldown()
                item:StartCooldown(cooldown - self.cooldown_reduction)
            end
        end
    end
end

modifier_fymryn_ability_3_debuff = class({})
function modifier_fymryn_ability_3_debuff:IsPurgable() return false end
function modifier_fymryn_ability_3_debuff:OnCreated(params)
    if not IsServer() then return end
    self:SetStackCount(1)
    self.target = EntIndexToHScript(params.target)
    local max_stacks = self:GetAbility():GetSpecialValueFor("attacks_hero")

    self.particle = ParticleManager:CreateParticle("particles/fymryn_test_stack.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(self.particle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(self.particle, 1, Vector(0, self:GetStackCount(), 0))
    self:AddParticle(self.particle, false, false, -1, false, false)

    if self:GetStackCount() >= max_stacks then
        local modifier_fymryn_ability_3 = self:GetParent():FindModifierByName("modifier_fymryn_ability_3")
        if modifier_fymryn_ability_3 then
            modifier_fymryn_ability_3:CooldownReduction(self:GetParent())
        end
        if self.particle then
            ParticleManager:DestroyParticle(self.particle, true)
        end
        local last_hit = ParticleManager:CreateParticle("particles/sxssss/refresh_cd.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
        ParticleManager:ReleaseParticleIndex(last_hit)
        local flash_particle = ParticleManager:CreateParticle("particles/fymryn/passive_aoe_flash.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.target)
        ParticleManager:ReleaseParticleIndex(flash_particle)
        local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self.target:GetAbsOrigin(), nil, self:GetAbility():GetSpecialValueFor("radius_damage"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO+DOTA_UNIT_TARGET_BASIC, 0, FIND_CLOSEST, false)
        for _, enemy in pairs(enemies) do
            ApplyDamage({victim = enemy, attacker = self:GetCaster(), ability = self:GetAbility(), damage = self:GetAbility():GetSpecialValueFor("damage_bonus_magical"), damage_type = DAMAGE_TYPE_MAGICAL})
        end
        self:GetParent():EmitSound("fymryn_passive_damage")
        self:Destroy()
    end
end

function modifier_fymryn_ability_3_debuff:OnRefresh(params)
    if not IsServer() then return end
    self:IncrementStackCount()
    self.target = EntIndexToHScript(params.target)
    local max_stacks = self:GetAbility():GetSpecialValueFor("attacks_hero")

    if self.particle then
        ParticleManager:SetParticleControl(self.particle, 1, Vector(0, self:GetStackCount(), 0))
    end
    if self:GetStackCount() >= max_stacks then
        local modifier_fymryn_ability_3 = self:GetParent():FindModifierByName("modifier_fymryn_ability_3")
        if modifier_fymryn_ability_3 then
            modifier_fymryn_ability_3:CooldownReduction(self:GetParent())
        end
        if self.particle then
            ParticleManager:DestroyParticle(self.particle, true)
        end
        local last_hit = ParticleManager:CreateParticle("particles/sxssss/refresh_cd.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
        ParticleManager:ReleaseParticleIndex(last_hit)
        local flash_particle = ParticleManager:CreateParticle("particles/fymryn/passive_aoe_flash.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.target)
        ParticleManager:ReleaseParticleIndex(flash_particle)
        local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self.target:GetAbsOrigin(), nil, self:GetAbility():GetSpecialValueFor("radius_damage"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO+DOTA_UNIT_TARGET_BASIC, 0, FIND_CLOSEST, false)
        for _, enemy in pairs(enemies) do
            ApplyDamage({victim = enemy, attacker = self:GetCaster(), ability = self:GetAbility(), damage = self:GetAbility():GetSpecialValueFor("damage_bonus_magical"), damage_type = DAMAGE_TYPE_MAGICAL})
        end
        self:GetParent():EmitSound("fymryn_passive_damage")
        self:Destroy()
    end
end