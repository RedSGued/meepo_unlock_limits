LinkLuaModifier("modifier_treant_filler_ability_burrow_animate", "heroes/treant/treant_filler_ability_burrow", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_treant_filler_ability_burrow", "heroes/treant/treant_filler_ability_burrow", LUA_MODIFIER_MOTION_NONE)

treant_filler_ability_burrow = class({})

function treant_filler_ability_burrow:GetIntrinsicModifierName()
    return "modifier_treant_filler_ability_burrow"
end

function treant_filler_ability_burrow:OnSpellStart()
    if not IsServer() then return end
    if not self:GetCaster():HasModifier("modifier_treant_filler_ability_activate_active") then return end
    if self:GetCaster():HasModifier("modifier_treant_filler_ability_burrow_animate") then return end
    self:GetCaster():EmitSound("Hero_NyxAssassin.Burrow.In")
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_treant_filler_ability_burrow_animate", {duration = 1.5})
end

modifier_treant_filler_ability_burrow_animate = class({})
function modifier_treant_filler_ability_burrow_animate:IsPurgable() return false end
function modifier_treant_filler_ability_burrow_animate:IsPurgeException() return false end
function modifier_treant_filler_ability_burrow_animate:IsHidden() return true end
function modifier_treant_filler_ability_burrow_animate:OnCreated()
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle( "particles/units/heroes/hero_nyx_assassin/nyx_assassin_burrow.vpcf", PATTACH_CUSTOMORIGIN, nil )
	ParticleManager:SetParticleControl( particle, 0, self:GetParent():GetAbsOrigin() )
	ParticleManager:SetParticleControlForward( particle, 0, self:GetParent():GetForwardVector() )
    ParticleManager:ReleaseParticleIndex(particle)
    self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_1)
end
function modifier_treant_filler_ability_burrow_animate:OnDestroy()
    if not IsServer() then return end
    local respawn_duration = 30
    if self:GetParent().original_filler then
        self:GetParent().original_filler:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_treant_filler_ability_activate_respawn", {duration = respawn_duration})
    end
    self:GetParent():AddNoDraw()
    self:GetParent():ForceKill(false)
end
function modifier_treant_filler_ability_burrow_animate:CheckState()
    return
    {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
    }
end

modifier_treant_filler_ability_burrow = class({})
function modifier_treant_filler_ability_burrow:IsPurgable() return false end
function modifier_treant_filler_ability_burrow:IsPurgeException() return false end
function modifier_treant_filler_ability_burrow:IsHidden() return true end
function modifier_treant_filler_ability_burrow:RemoveOnDeath() return false end
function modifier_treant_filler_ability_burrow:DeclareFunctions()
    return
    {
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end
function modifier_treant_filler_ability_burrow:CustomOnTakeDamage(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    if params.attacker == self:GetParent() then return end
    self:GetAbility():StartCooldown(3)
end
