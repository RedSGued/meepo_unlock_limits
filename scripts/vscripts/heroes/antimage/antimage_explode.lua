antimage_explode = class({})

LinkLuaModifier("modifier_antimage_explode", "abilities/antimage_explode.lua", LUA_MODIFIER_MOTION_NONE)

function antimage_explode:OnSpellStart()
    EmitSoundOn("EMP_FULL_SOUND", self:GetCaster())
    Timers:CreateTimer(1,function()
        if self:GetCaster():GetCurrentActiveAbility() == self then
            local player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID())
            if player then
               CustomGameEventManager:Send_ServerToPlayer(player, "antimage_malo_manavin", {}) 
            end
        end
    end)
    if self:GetCaster():GetModelName() ~= "models/antimage/am_geometry.vmdl" or self:GetCaster():GetModelName() ~= "models/antimage/fly_model/fly_am.vmdl" then
        self.p1 = ParticleManager:CreateParticle("models/antimage/particles/emp/emp_cast.vpcf", PATTACH_POINT, self:GetCaster())
    end

    self:GetCaster():StartGesture(ACT_DOTA_TAUNT)
    Timers:CreateTimer(1,function()
        -- if self:GetCaster():GetCurrentActiveAbility() == self then
            self.p = ParticleManager:CreateParticle("particles/demon_antimage/emp/particle/antimage_emp.vpcf", PATTACH_WORLDORIGIN, nil)
            ParticleManager:SetParticleControl(self.p, 0, self:GetCaster():GetOrigin())
            ParticleManager:SetParticleControlForward(self.p, 0, self:GetCaster():GetForwardVector())
            ParticleManager:SetParticleControl(self.p, 1, Vector(6000,6000,6000))
        -- end
    end)
end

function antimage_explode:OnAbilityPhaseStart()
    if self:GetCaster():HasModifier("modifier_antimage_demon_form") then
        local player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID())
        CustomGameEventManager:Send_ServerToPlayer(player, "CreateIngameErrorMessage", {message = "#dota_hud_error_demon"})
        self:GetCaster():Stop()
        return
    end
end

function antimage_explode:OnChannelFinish(bInterrupted)
    if bInterrupted then
        if IsServer() then
            local player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID())
            if player then
            CustomGameEventManager:Send_ServerToPlayer(player, "antimage_malo_manavin_delete", {}) 
            end
        end
        StopSoundOn("EMP_FULL_SOUND", self:GetCaster())
        self:GetCaster():RemoveGesture(ACT_DOTA_TAUNT)
        ParticleManager:DestroyParticle(self.p, true)
        ParticleManager:ReleaseParticleIndex(self.p)
        ParticleManager:DestroyParticle(self.p1, true)
        ParticleManager:ReleaseParticleIndex(self.p1)
    else
        StopSoundOn("EMP_FULL_SOUND", self:GetCaster())
        self:cast()
        p = ParticleManager:CreateParticle("particles/demon_antimage/emp/particle/antimage_emp_endcap.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(p, 0, self:GetCaster():GetOrigin()+ self:GetCaster():GetForwardVector()*400)
        ParticleManager:SetParticleControl(p, 1, Vector(6000,6000,6000))
        ParticleManager:ReleaseParticleIndex(p)
        p = ParticleManager:CreateParticle("particles/demon_antimage/emp/particle/antimage_emp_endcap_ring_large.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(p, 0, self:GetCaster():GetOrigin() + self:GetCaster():GetForwardVector()*400)
        ParticleManager:SetParticleControl(p, 1, Vector(6000,6000,6000))
        ParticleManager:ReleaseParticleIndex(p)
        ParticleManager:DestroyParticle(self.p1, true)
        ParticleManager:ReleaseParticleIndex(self.p1)
    end
end

function antimage_explode:cast()
    -- StopSoundOn("EMP_FULL_SOUND", self:GetCaster())
    self:GetCaster():RemoveGesture(ACT_DOTA_TAUNT)
    local persent = 100
    self.hited = {}
    local radius = 0
    Timers:CreateTimer(0.03,function()
        local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_MANA_ONLY, FIND_ANY_ORDER, false)
        for _,u in pairs(units) do
            if not self.hited[u] then
                EmitSoundOn("emp_vzriv", u)
                local pcf = ParticleManager:CreateParticle("particles/econ/items/antimage/antimage_weapon_basher_ti5/antimage_manavoid_ti_5.vpcf", PATTACH_POINT, u)
                ParticleManager:SetParticleControl(pcf, 1, Vector(0, 0, 0))
                ParticleManager:ReleaseParticleIndex(pcf)
                EmitSoundOn("Hero_Antimage.ManaVoid", u)
                u:SetMana(0)
                self.hited[u] = true
                EmitSoundOn("explode", u)
                -- self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_antimage_explode", {duration = 30, mana_shield = burn})
            end
        end
        radius = radius + 200
        if radius < 20000 then
            return FrameTime()
        end
    end)
end

modifier_antimage_explode = class({})
--Classifications template
function modifier_antimage_explode:IsHidden()
    return false
end

function modifier_antimage_explode:IsDebuff()
    return false
end

function modifier_antimage_explode:IsPurgable()
    return true
end

function modifier_antimage_explode:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_antimage_explode:IsStunDebuff()
    return false
end

function modifier_antimage_explode:RemoveOnDeath()
    return true
end

function modifier_antimage_explode:DestroyOnExpire()
    return true
end

function modifier_antimage_explode:OnCreated(data)
    if not IsServer() then
        return
    end
    self.shield_max = data.mana_shield
    self.shield_current = data.mana_shield
    self:SetHasCustomTransmitterData( true )
end

function modifier_antimage_explode:OnRefresh(data)
    if not IsServer() then
        return
    end
    print(data.mana_shield)
    self.shield_max = data.mana_shield + self.shield_max
    self.shield_current = data.mana_shield + self.shield_current
    self:SendBuffRefreshToClients()
end

function modifier_antimage_explode:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT
	}
end

function modifier_antimage_explode:GetModifierIncomingDamageConstant(data)
    if IsClient() then
        if data.report_max then
            return self.shield_max
        else
            return self.shield_current
        end
    end
    local remain = self.shield_current - data.damage
    if remain > 0 then
        self.shield_current = self.shield_current - data.damage
        self:SendBuffRefreshToClients()
        return -data.damage
    else
        self.shield_current = 0
        self:SendBuffRefreshToClients()
        return -self.shield_current
    end
end

function modifier_antimage_explode:AddCustomTransmitterData()
    return {
        shield_max = self.shield_max,
        shield_current = self.shield_current,
    }
end

function modifier_antimage_explode:HandleCustomTransmitterData( data )
    self.shield_max = data.shield_max
    self.shield_current = data.shield_current
end
