modifier_unlock_limits_druid_special_bear_in_form = class({})
function modifier_unlock_limits_druid_special_bear_in_form:IsHidden() return true end
function modifier_unlock_limits_druid_special_bear_in_form:IsPurgable() return false end
function modifier_unlock_limits_druid_special_bear_in_form:IsPurgeException() return false end
function modifier_unlock_limits_druid_special_bear_in_form:RemoveOnDeath() return false end

function modifier_unlock_limits_druid_special_bear_in_form:OnCreated()
    if not IsServer() then return end
    self.modifier_bear = nil
    self:GetParent():AddNoDraw()
    self:StartIntervalThink(FrameTime())
end

function modifier_unlock_limits_druid_special_bear_in_form:OnIntervalThink()
    if not IsServer() then return end
    if self.bear then
        if self.bear and not self.bear:IsNull() and not self.bear:IsAlive() then
            self.bear = nil
        elseif self.bear then
            self:GetParent():SetAbsOrigin(self.bear:GetAbsOrigin())
        end
        return
    end
    local find_bears = FindUnitsInRadius( self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD, FIND_ANY_ORDER, false )
    for _, unit in pairs(find_bears) do
        if unit and unit:GetClassname() == "npc_dota_lone_druid_bear" then
            self.bear = unit
            self.bear:SetBaseMoveSpeed(min(self.bear:GetBaseMoveSpeed(), 450))
            if self.modifier_bear and not self.modifier_bear:IsNull() then
                self.modifier_bear:Destroy()
                self.modifier_bear = nil
            end
            self.modifier_bear = self.bear:AddNewModifier(self:GetCaster(), self:GetCaster():GetEmptyAbilityHandler(), "modifier_unlock_limits_druid_special_bear_in_form_buff", {})
            self.modifier_bear.main_mod = self
            local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_life_stealer/life_stealer_infest_cast.vpcf", PATTACH_WORLDORIGIN, nil)
            ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin() + Vector(0,0,100))
            ParticleManager:SetParticleControlEnt(particle, 1, self.bear, PATTACH_POINT_FOLLOW, "attach_hitloc", self.bear:GetAbsOrigin(), true)
            ParticleManager:ReleaseParticleIndex(particle)
            self:GetParent():EmitSound("Hero_LifeStealer.Infest")
            CustomGameEventManager:Send_ServerToPlayer(self:GetParent():GetPlayerOwner(), "set_unit_target", {unit = self.bear:entindex()})
            local lone_druid_spirit_bear_infest_caster = self.bear:FindAbilityByName("lone_druid_spirit_bear_infest_caster")
            if not lone_druid_spirit_bear_infest_caster then
                local lone_druid_spirit_bear_infest_caster = self.bear:AddAbility("lone_druid_spirit_bear_infest_caster")
                lone_druid_spirit_bear_infest_caster.caster = self:GetCaster()
                lone_druid_spirit_bear_infest_caster:SetLevel(1)
                Timers:CreateTimer(0.2, function()
                    if lone_druid_spirit_bear_infest_caster:GetAbilityIndex() ~= 5 then
                        self.bear:SwapAbilities(self.bear:GetAbilityByIndex(5):GetAbilityName(), "lone_druid_spirit_bear_infest_caster", false, true)
                        lone_druid_spirit_bear_infest_caster:SetAbilityIndex(5)
                    end
                end)
            end
            if lone_druid_spirit_bear_infest_caster then
                lone_druid_spirit_bear_infest_caster:SetActivated(true)
            end
            break
        end
    end
end

function modifier_unlock_limits_druid_special_bear_in_form:OnDestroy()
    if not IsServer() then return end
    if self.bear_is_death and self.attacker_death then
        if self.attacker_death:IsHero() then
            self:GetParent():Kill(nil, self.attacker_death)
        else
            self:GetParent():ForceKill(false)
        end
    end
    self:GetParent():EmitSound("Hero_LifeStealer.Consume")
    self:GetParent():RemoveNoDraw()
end

function modifier_unlock_limits_druid_special_bear_in_form:DeclareFunctions()
    return
    {
        MODIFIER_EVENT_ON_DEATH,
    }
end

function modifier_unlock_limits_druid_special_bear_in_form:CustomOnDeath(params)
    if not IsServer() then return end
    if params.unit and params.unit:GetClassname() == "npc_dota_lone_druid_bear" and params.attacker and params.attacker:GetTeamNumber() ~= self:GetParent():GetTeamNumber() then
        self.bear_is_death = true
        self.attacker_death = params.attacker
        self:Destroy()
    end
end

function modifier_unlock_limits_druid_special_bear_in_form:CheckState()
    return
    {
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_OUT_OF_GAME] = true,
    }
end

modifier_unlock_limits_druid_special_bear_in_form_buff = class({})
function modifier_unlock_limits_druid_special_bear_in_form_buff:IsHidden() return true end
function modifier_unlock_limits_druid_special_bear_in_form_buff:IsPurgable() return false end
function modifier_unlock_limits_druid_special_bear_in_form_buff:IsPurgeException() return false end
function modifier_unlock_limits_druid_special_bear_in_form_buff:RemoveOnDeath() return true end

function modifier_unlock_limits_druid_special_bear_in_form_buff:OnCreated()
    if not IsServer() then return end
    self:SetHasCustomTransmitterData(true)
    self.damage = self:GetCaster():GetAverageTrueAttackDamage(nil)
    self:StartIntervalThink(1)
    self:OnIntervalThink()
end

function modifier_unlock_limits_druid_special_bear_in_form_buff:AddCustomTransmitterData()
    self.transmitter_data = self.transmitter_data or {}
    self.transmitter_data =
    {
        damage = self.damage
    }
	return self.transmitter_data
end

function modifier_unlock_limits_druid_special_bear_in_form_buff:HandleCustomTransmitterData(data)
    if data.damage then 
        self.damage = data.damage 
    end
end

function modifier_unlock_limits_druid_special_bear_in_form_buff:OnIntervalThink()
    if not IsServer() then return end
    self.damage = self:GetCaster():GetAverageTrueAttackDamage(nil)
    self:SendBuffRefreshToClients()
end

function modifier_unlock_limits_druid_special_bear_in_form_buff:OnDestroy()
    if not IsServer() then return end
    if self.main_mod then
        self.main_mod:Destroy()
    end
    self:GetCaster():RemoveModifierByName("modifier_unlock_limits_druid_special_bear_in_form")
end

function modifier_unlock_limits_druid_special_bear_in_form_buff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_HEALTH_BONUS,
    }
end

function modifier_unlock_limits_druid_special_bear_in_form_buff:GetEffectName()
    return "particles/lone_druid_custom/lone_druid_custom_infest.vpcf"
end

function modifier_unlock_limits_druid_special_bear_in_form_buff:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end

function modifier_unlock_limits_druid_special_bear_in_form_buff:GetModifierPreAttack_BonusDamage()
    return self.damage
end

function modifier_unlock_limits_druid_special_bear_in_form_buff:GetModifierHealthBonus()
    return self:GetCaster():GetMaxHealth()
end