aghanim_mad_wrench_buff = class({})

function aghanim_mad_wrench_buff:GetTexture() return "aghanim_wrench" end

function aghanim_mad_wrench_buff:OnSpellStart()
    if not IsServer() then return end
    local modifier_aghanim_mad_wrench_buff = self:GetCaster():FindModifierByName("modifier_aghanim_mad_wrench_buff")
    if modifier_aghanim_mad_wrench_buff then
        modifier_aghanim_mad_wrench_buff.use = true
        modifier_aghanim_mad_wrench_buff:Destroy()
    end
end

modifier_aghanim_mad_wrench_buff = class({})

function modifier_aghanim_mad_wrench_buff:IsPurgeException() return false end
function modifier_aghanim_mad_wrench_buff:IsPurgable() return false end
function modifier_aghanim_mad_wrench_buff:IsHidden() return true end

function modifier_aghanim_mad_wrench_buff:OnCreated(params)
    if not IsServer() then return end
    self.target = EntIndexToHScript(params.target)
    self.use = false
    local aghanim_mad_wrench_buff = self:GetCaster():FindAbilityByName("aghanim_mad_wrench_buff")
    if aghanim_mad_wrench_buff then
        aghanim_mad_wrench_buff:SetLevel(1)
    end
    self:GetParent():SwapAbilities("aghanim_mad_wrench", "aghanim_mad_wrench_buff", false, true)
end

function modifier_aghanim_mad_wrench_buff:OnDestroy()
    if not IsServer() then return end
    print("нет нет нет")
    if not self:GetParent():HasModifier("modifier_aghanim_change_style_main_mad") then return end
    print("asasas")
    self:GetParent():SwapAbilities("aghanim_mad_wrench_buff", "aghanim_mad_wrench", false, true)

    local aghanim_mad_wrench = self:GetCaster():FindAbilityByName("aghanim_mad_wrench")
    if aghanim_mad_wrench then
        aghanim_mad_wrench:EndCooldown()
        aghanim_mad_wrench:UseResources(false, false, false, true)
    end

    if self.use then
        self.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_mad_wrench_pull", {duration = 0.5, target = self:GetCaster():entindex()})
        self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_aghanim_mad_wrench_pull", {duration = 0.5, target = self.target:entindex()})
    end
end

modifier_aghanim_mad_wrench_pull = class({})

function modifier_aghanim_mad_wrench_pull:IsHidden() return true end
function modifier_aghanim_mad_wrench_pull:GetTexture() return "aghanim_wrench" end

function modifier_aghanim_mad_wrench_pull:OnCreated(params)
    if not IsServer() then return end

    self.target = EntIndexToHScript(params.target)

    self:GetParent():EmitSound("Birzha.LichChain")

    local effect_cast = ParticleManager:CreateParticle( "particles/aghanim_wrength_chainpair.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.target )
    ParticleManager:SetParticleControlEnt( effect_cast, 1, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
    ParticleManager:SetParticleControl( effect_cast, 2, Vector( 1.25, 0, 0 ) )
    ParticleManager:ReleaseParticleIndex( effect_cast )

    local distance = self.target:GetAbsOrigin() - self:GetParent():GetAbsOrigin()
    distance = distance:Length2D()

    self.pull_units_per_second = distance / 1500

    if self:ApplyHorizontalMotionController() == false then 
        self:Destroy()
        return
    end
end

function modifier_aghanim_mad_wrench_pull:UpdateHorizontalMotion( me, dt )
    if not IsServer() then return end
    local distance = self.target:GetOrigin() - me:GetOrigin()

    if distance:Length2D() > 60 then
        me:SetOrigin( me:GetOrigin() + distance:Normalized() * 1500 * dt )
    else
        self:Destroy()
    end
end

function modifier_aghanim_mad_wrench_pull:OnDestroy()
    if not IsServer() then return end
    self:GetParent():StopSound("Birzha.LichChain")
    self:GetParent():RemoveHorizontalMotionController( self )
end

modifier_aghanim_mad_wrench = class({})

function modifier_aghanim_mad_wrench:GetTexture() return "aghanim_wrench" end

function modifier_aghanim_mad_wrench:OnCreated()
    if not IsServer() then return end
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    local effect_cast = ParticleManager:CreateParticle( "particles/aghanim_wrength_chainpair.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
    ParticleManager:SetParticleControlEnt( effect_cast, 1, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
    ParticleManager:SetParticleControl( effect_cast, 2, Vector( self:GetDuration(), 0, 0 ) )
    ParticleManager:ReleaseParticleIndex( effect_cast )
    self:StartIntervalThink(0.5)
end

function modifier_aghanim_mad_wrench:OnIntervalThink()
    if not IsServer() then return end
    ApplyDamage({attacker = self:GetCaster(), victim = self:GetParent(), ability = self:GetAbility(), damage = self.damage, damage_type = DAMAGE_TYPE_MAGICAL})
end

function modifier_aghanim_mad_wrench:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = true,
    }
end

function modifier_aghanim_mad_wrench:OnDestroy()
    if not IsServer() then return end
    self:GetCaster():RemoveModifierByName("modifier_aghanim_mad_wrench_buff")
end
