LinkLuaModifier( "modifier_item_time_rune", "items/rune/item_time_rune.lua", LUA_MODIFIER_MOTION_NONE )

item_time_rune = class({})

function item_time_rune:OnSpellStart()
	EmitSoundOn("Rune.Arcane", self:GetCaster())
    local abi = self
    local caster = self:GetCaster()
    
    caster:AddNewModifier(caster, abi, "modifier_item_time_rune", {duration = 28})

    map_edge.is_time_rune_active = true
    
    send_nolimit_notification("#time_rune_pickup")

    local time = 0
    Timers:CreateTimer(FrameTime(),function()
        if time >= 5 then
            return
        end
        time = time + FrameTime()

        Convars:SetFloat("host_timescale", EaseInCubic(1, 0.5, time / 5))

        return FrameTime()
    end)


    self:SpendCharge(0)
end

modifier_item_time_rune = class({})
function modifier_item_time_rune:IsHidden() return false end
function modifier_item_time_rune:IsDebuff() return false end
function modifier_item_time_rune:IsPurgable() return false end
function modifier_item_time_rune:IsPurgeException() return false end
function modifier_item_time_rune:IsStunDebuff() return false end
function modifier_item_time_rune:RemoveOnDeath() return false end
function modifier_item_time_rune:DestroyOnExpire() return true end

function modifier_item_time_rune:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_CASTTIME_PERCENTAGE,
        MODIFIER_PROPERTY_MOVESPEED_MAX,
        MODIFIER_PROPERTY_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_TURN_RATE_PERCENTAGE,
        MODIFIER_PROPERTY_IGNORE_ATTACKSPEED_LIMIT,
        MODIFIER_PROPERTY_ATTACKSPEED_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_PROJECTILE_SPEED_BONUS,
    }
end

-- function modifier_item_time_rune:GetEffectName()
--     return "particles/flash_boost_thirst_owner.vpcf"
-- end

-- function modifier_item_time_rune:GetEffectAttachType()
--     return PATTACH_ABSORIGIN_FOLLOW
-- end

function modifier_item_time_rune:OnCreated()
    if not IsServer() then return end
    self.percent_attack_speed = 100
    self.movespeed = self:GetCaster():GetMoveSpeedModifier(self:GetParent():GetBaseMoveSpeed(), true)
    self.attack_time = self:GetCaster():GetBaseAttackTime() / 2
    self.attackspeed = self:GetCaster():GetDisplayAttackSpeed() * 2
    self.proj_speed = self:GetCaster():GetProjectileSpeed()
    self.stun = true
    self:StartIntervalThink(FrameTime())
    self.duration_stun = 0
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("particles/vip_gold.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    self:AddParticle(particle, false, false, -1, false, true)

    -- EmitGlobalSound("Birzha.flash_global_ult")
end

function modifier_item_time_rune:OnDestroy()
    if not IsServer() then return end
    -- StopGlobalSound("Birzha.flash_global_ult")
    Convars:SetFloat("host_timescale", 1)
    map_edge.is_time_rune_active = false

    -- if not self:GetParent():IsAlive() then
    --     local time = 0
    --     Timers:CreateTimer(FrameTime(),function()
    --         if time >= 5 then
    --             Convars:SetFloat("host_timescale", 1)
    --             return
    --         end
    --         time = time + FrameTime()

    --         Convars:SetFloat("host_timescale", EaseOutCubic(0.5, 1, time / 5))

    --         return FrameTime()
    --     end)
    -- else
        -- Convars:SetFloat("host_timescale", 1)
    -- end
    
    -- self:GetAbility():UseResources(false, false, false, true)
    -- self:GetAbility():SetActivated(true)
end

function modifier_item_time_rune:OnIntervalThink()
    if not IsServer() then return end
    if self:GetRemainingTime() < 5 then
        local remainingTime = self:GetRemainingTime()
        Convars:SetFloat("host_timescale", EaseOutCubic(0.5, 1, (5 - remainingTime) / 5))
    end

    if self:GetElapsedTime() < 5 then
        self:GetParent():CalculateStatBonus(false)
    end
    if self.duration_stun < 3 then
        self.duration_stun = self.duration_stun + FrameTime()
    end

    if self:GetCaster():GetDisplayAttackSpeed() > 1400 then
        self.percent_attack_speed = self.percent_attack_speed - 5
    else
        if self.duration_stun >= 2 then
            self.stun = false
            self:GetCaster():RemoveModifierByName("modifier_item_time_rune_anim")
        end
    end

    if self.stun == false then
        for i = 1, self:GetParent():GetAbilityCount() do
            local hAbility = self:GetParent():GetAbilityByIndex(i - 1)
            if hAbility and hAbility.GetCooldownTimeRemaining then
                local flRemaining = hAbility:GetCooldownTimeRemaining()
                if 0.3 < flRemaining then
                    if hAbility then
                        hAbility:EndCooldown()
                        hAbility:StartCooldown(flRemaining-0.5*FrameTime())
                    end
                end
            end
        end
        for i = 0, 6 do
            local hAbility = self:GetParent():GetItemInSlot(i)
            if hAbility and hAbility.GetCooldownTimeRemaining then
                local flRemaining = hAbility:GetCooldownTimeRemaining()
                if 0.3 < flRemaining then
                    if hAbility then
                        hAbility:EndCooldown()
                        hAbility:StartCooldown(flRemaining-0.5*FrameTime())
                    end
                end
            end
        end
    end
end

function modifier_item_time_rune:GetModifierAttackSpeedBaseOverride()
    if IsClient() then return end
    if not self.attack_time then return end
    return self.attack_time * 1/Convars:GetFloat("host_timescale") / 2
end

function modifier_item_time_rune:GetModifierAttackSpeedPercentage()
    if IsClient() then return end
    if not self.percent_attack_speed then return end
    return self.percent_attack_speed * 1/Convars:GetFloat("host_timescale") / 2
end

function modifier_item_time_rune:GetModifierTurnRate_Percentage()
    if IsClient() then return end
    return 100 * 1/Convars:GetFloat("host_timescale") / 2
end

function modifier_item_time_rune:GetModifierPercentageCasttime()
    if IsClient() then return end
    return 50 * 1/Convars:GetFloat("host_timescale") / 2
end

function modifier_item_time_rune:GetModifierAttackSpeed_Limit()
    if IsClient() then return end
    return 1 * 1/Convars:GetFloat("host_timescale") / 2
end

function modifier_item_time_rune:GetModifierMoveSpeedBonus_Constant()
    if IsClient() then return end
    if not self.movespeed then return end
    return self.movespeed * 1/Convars:GetFloat("host_timescale") - self.movespeed
end

function modifier_item_time_rune:GetModifierProjectileSpeedBonus()
    if IsClient() then return end
    if not self.proj_speed then return end
    return self.proj_speed * 1/Convars:GetFloat("host_timescale") / 2
end
