LinkLuaModifier("modifier_treant_filler_ability_activate_passive", "heroes/treant/treant_filler_ability_activate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_treant_filler_ability_activate_active", "heroes/treant/treant_filler_ability_activate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_treant_filler_ability_activate_animate", "heroes/treant/treant_filler_ability_activate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_treant_filler_ability_activate_respawn", "heroes/treant/treant_filler_ability_activate", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_treant_filler_ability_activate_die_animation", "heroes/treant/treant_filler_ability_activate", LUA_MODIFIER_MOTION_NONE)

treant_filler_ability_activate = class({})

function treant_filler_ability_activate:GetIntrinsicModifierName()
    return "modifier_treant_filler_ability_activate_passive"
end

function treant_filler_ability_activate:OnSpellStart()
    if not IsServer() then return end
    if self:GetCaster():HasModifier("modifier_treant_filler_ability_burrow_animate") then return end
    if self:GetCaster():HasModifier("modifier_treant_filler_ability_activate_active") then
        self:GetCaster():EmitSound("spider_down")
        self:GetCaster():StartGesture(ACT_DOTA_CAST_COLD_SNAP)
        local modifier_treant_filler_ability_activate_active = self:GetCaster():FindModifierByName("modifier_treant_filler_ability_activate_active")
        if modifier_treant_filler_ability_activate_active then
            modifier_treant_filler_ability_activate_active:Destroy()
        end
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_treant_filler_ability_activate_animate", {duration = 1.7})
        self:StartCooldown(3)
    else
        self:GetCaster():EmitSound("spider_up")
        self:GetCaster():StartGesture(ACT_DOTA_CAST_TORNADO)
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_treant_filler_ability_activate_active", {})
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_treant_filler_ability_activate_animate", {duration = 1.7})
        self:StartCooldown(3)
    end
end

modifier_treant_filler_ability_activate_passive = class({})
function modifier_treant_filler_ability_activate_passive:IsHidden() return self:GetCaster():HasModifier("modifier_treant_filler_ability_activate_active") end
function modifier_treant_filler_ability_activate_passive:IsPurgable() return false end
function modifier_treant_filler_ability_activate_passive:IsPurgeException() return false end
function modifier_treant_filler_ability_activate_passive:RemoveOnDeath() return false end
function modifier_treant_filler_ability_activate_passive:CheckState()
    if self:GetCaster():HasModifier("modifier_treant_filler_ability_activate_active") then
        return
    end
    return
    {
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
    }
end

function modifier_treant_filler_ability_activate_passive:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.1)
end

function modifier_treant_filler_ability_activate_passive:OnIntervalThink()
    if not IsServer() then return end
    if self:GetCaster():HasModifier("modifier_treant_filler_ability_activate_active") then
        return
    end
    local heal = (self:GetParent():GetMaxHealth() / 100 * self:GetAbility():GetSpecialValueFor("health_regen")) * 0.1
    self:GetCaster():Heal(heal, self:GetAbility())
end

function modifier_treant_filler_ability_activate_passive:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_DISABLE_TURNING,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_PROPERTY_MIN_HEALTH
    }
end

function modifier_treant_filler_ability_activate_passive:GetModifierIncomingDamage_Percentage()
    if self:GetCaster():HasModifier("modifier_treant_filler_ability_activate_active") then
        return
    end
    return self:GetAbility():GetSpecialValueFor("incoming_damage")
end

function modifier_treant_filler_ability_activate_passive:GetMinHealth()
    return 1
end

function modifier_treant_filler_ability_activate_passive:CustomOnTakeDamage(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    if self:GetParent():HasModifier("modifier_treant_filler_ability_activate_die_animation") then return end
    if self:GetParent():GetHealth() > 1 then return end
    local heroes = HeroList:GetAllHeroes()
    for _, hero in pairs ( heroes ) do
        if hero ~= nil and hero:IsRealHero() and hero:GetTeamNumber() == DOTA_TEAM_BADGUYS then
            hero:ModifyGold(100, true, 0)
            SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD , hero, 100, nil)
        end
    end
    self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_treant_filler_ability_activate_die_animation", {duration = 3})
end

function modifier_treant_filler_ability_activate_passive:GetModifierDisableTurning()
    if self:GetCaster():HasModifier("modifier_treant_filler_ability_activate_active") then
        return
    end
    return 1
end

modifier_treant_filler_ability_activate_active = class({})
function modifier_treant_filler_ability_activate_active:IsPurgable() return false end
function modifier_treant_filler_ability_activate_active:IsPurgeException() return false end
function modifier_treant_filler_ability_activate_active:IsHidden() return true end
function modifier_treant_filler_ability_activate_active:RemoveOnDeath() return false end
function modifier_treant_filler_ability_activate_active:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
        MODIFIER_PROPERTY_MODEL_SCALE
    }
end
function modifier_treant_filler_ability_activate_active:GetActivityTranslationModifiers()
    return "active"
end
function modifier_treant_filler_ability_activate_active:GetModifierModelScale()
    return -18
end

modifier_treant_filler_ability_activate_animate = class({})
function modifier_treant_filler_ability_activate_animate:IsHidden() return true end
function modifier_treant_filler_ability_activate_animate:IsPurgable() return false end
function modifier_treant_filler_ability_activate_animate:IsPurgeException() return false end
function modifier_treant_filler_ability_activate_animate:CheckState()
    return
    {
        [MODIFIER_STATE_STUNNED] = true,
    }
end

modifier_treant_filler_ability_activate_die_animation = class({})
function modifier_treant_filler_ability_activate_die_animation:IsHidden() return true end
function modifier_treant_filler_ability_activate_die_animation:IsPurgable() return false end
function modifier_treant_filler_ability_activate_die_animation:IsPurgeException() return false end
function modifier_treant_filler_ability_activate_die_animation:RemoveOnDeath() return false end
function modifier_treant_filler_ability_activate_die_animation:OnCreated()
    if not IsServer() then return end
    self:GetCaster():StartGesture(ACT_DOTA_DIE)
end
function modifier_treant_filler_ability_activate_die_animation:CheckState()
    return
    {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_OUT_OF_GAME] = true,
    }
end
function modifier_treant_filler_ability_activate_die_animation:OnDestroy()
    if not IsServer() then return end
    local respawn_duration = 60
    if self:GetParent().original_filler then
        self:GetParent().original_filler:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_treant_filler_ability_activate_respawn", {duration = respawn_duration})
    end
    self:GetParent():AddNoDraw()
    self:GetParent():ForceKill(false)
end

modifier_treant_filler_ability_activate_respawn = class({})
function modifier_treant_filler_ability_activate_respawn:IsHidden() return true end
function modifier_treant_filler_ability_activate_respawn:IsPurgable() return false end
function modifier_treant_filler_ability_activate_respawn:IsPurgeException() return false end
function modifier_treant_filler_ability_activate_respawn:RemoveOnDeath() return false end
function modifier_treant_filler_ability_activate_respawn:OnCreated()
    if not IsServer() then return end
    self:GetParent():RemoveModifierByName("modifier_treant_tower_disabled")
    self:GetParent():Stop()
    self:GetParent():AddNoDraw()
    local particle = ParticleManager:CreateParticle("particles/treant_protector_boss/respawn_timer/respawn_timer_model.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, GetGroundPosition(self:GetParent():GetAbsOrigin(), nil) + Vector(0,0,50))
    ParticleManager:SetParticleControl(particle, 1, Vector(self:GetDuration(),2,0))
    self:AddParticle(particle, false, false, -1, false, false)
end

function modifier_treant_filler_ability_activate_respawn:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_FIXED_DAY_VISION,
        MODIFIER_PROPERTY_FIXED_NIGHT_VISION,
        MODIFIER_PROPERTY_BONUS_VISION_PERCENTAGE,
        MODIFIER_PROPERTY_DONT_GIVE_VISION_OF_ATTACKER,
    }
end
function modifier_treant_filler_ability_activate_respawn:GetBonusVisionPercentage() 
    return -100  
end
    
function modifier_treant_filler_ability_activate_respawn:GetFixedDayVision()
    return 0
end
    
function modifier_treant_filler_ability_activate_respawn:GetFixedNightVision()
    return 0
end

function modifier_treant_filler_ability_activate_respawn:GetModifierNoVisionOfAttacker() 
    return 1  
end 

function modifier_treant_filler_ability_activate_respawn:CheckState()
    return
    {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_OUT_OF_GAME] = true,
    }
end

function modifier_treant_filler_ability_activate_respawn:OnDestroy()
    if not IsServer() then return end
    self:GetParent():RemoveModifierByName("modifier_treant_filler_ability_activate_active")
    if self:GetParent().spawn_origin then
        FindClearSpaceForUnit(self:GetParent(), self:GetParent().spawn_origin, true)
    end
    self:GetParent():RemoveNoDraw()
    self:GetParent():SetHealth(self:GetParent():GetMaxHealth())
    if self:GetParent():HasModifier("modifier_treant_filler_ability_activate_active") then
        self:GetParent():MoveToPositionAggressive(FORT_ALIVE_BOSS:GetAbsOrigin())
    end
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_tiny/tiny_transform_lvl4.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:ReleaseParticleIndex(particle)
end