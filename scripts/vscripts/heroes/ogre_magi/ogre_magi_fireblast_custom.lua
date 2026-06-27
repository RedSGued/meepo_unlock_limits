LinkLuaModifier("modifier_ogre_magi_fireblast_custom", "heroes/ogre_magi/ogre_magi_fireblast_custom", LUA_MODIFIER_MOTION_NONE)

ogre_magi_fireblast_custom = class({})

function ogre_magi_fireblast_custom:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "ogre_magi_fireblast_30lvl"
    end
    return "ogre_magi_fireblast"
end

function ogre_magi_fireblast_custom:Precache( context )
    PrecacheResource( "particle", "particles/units/heroes/hero_ogre_magi/ogre_magi_fireblast.vpcf", context )
end

function ogre_magi_fireblast_custom:GetIntrinsicModifierName()
    return "modifier_ogre_magi_fireblast_custom"
end

function ogre_magi_fireblast_custom:OnSpellStart(new_target, dumb)
	if not IsServer() then return end
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
    if new_target then
        target = new_target
    end
	if target:TriggerSpellAbsorb( self ) then return end
    self:GetCaster():EmitSound("Hero_OgreMagi.Fireblast.Cast")
    self:StunTarget(target)
    local modifier_ogre_magi_multicast_custom = caster:FindModifierByName("modifier_ogre_magi_multicast_custom")
    if modifier_ogre_magi_multicast_custom then
        local count = modifier_ogre_magi_multicast_custom:GetMultiCastCount()
        if count > 0 then
            for i=1, count do
                Timers:CreateTimer(0.6*i, function()
                    self:StunTarget(target)
                end)
            end
        end
    end
end

function ogre_magi_fireblast_custom:StunTarget(target)
    local duration = self:GetSpecialValueFor( "stun_duration" )
	local damage = self:GetSpecialValueFor( "fireblast_damage" )
    ApplyDamage( { victim = target, attacker = self:GetCaster(), damage = damage, damage_type = self:GetAbilityDamageType(), ability = self } )
	target:AddNewModifier( self:GetCaster(), self,  "modifier_stunned",  {duration = duration * (1-target:GetStatusResistance())})
    local particle = ParticleManager:CreateParticle( "particles/units/heroes/hero_ogre_magi/ogre_magi_fireblast.vpcf", PATTACH_ABSORIGIN_FOLLOW, target )
	ParticleManager:SetParticleControlEnt( particle, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
	ParticleManager:SetParticleControl( particle, 1, target:GetOrigin() )
	ParticleManager:ReleaseParticleIndex( particle )
	target:EmitSound("Hero_OgreMagi.Fireblast.Target")
end

modifier_ogre_magi_fireblast_custom = class({})
function modifier_ogre_magi_fireblast_custom:IsHidden() return true end
function modifier_ogre_magi_fireblast_custom:IsPurgable() return false end
function modifier_ogre_magi_fireblast_custom:IsPurgeException() return false end
function modifier_ogre_magi_fireblast_custom:RemoveOnDeath() return false end
function modifier_ogre_magi_fireblast_custom:DeclareFunctions()
    return
    {
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_ogre_magi_fireblast_custom:CustomOnAttackLanded(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end
    if params.target == self:GetParent() then return end
    if params.target:GetTeamNumber() == self:GetParent():GetTeamNumber() then return end
    if params.target:IsTower() then return end
    if self:GetAbility():GetLevel() <= 0 then return end
    local fireblast_proc = self:GetAbility():GetSpecialValueFor("fireblast_proc")
    if fireblast_proc > 0 then
        if RollPercentage(fireblast_proc) then
            self:GetAbility():StunTarget(params.target)
        end
    end
    if self:GetAbility():bIsUpgraded() then
        if params.target:IsStunned() then
            local cooldown = self:GetAbility():GetCooldownTimeRemaining() - 1
            self:GetAbility():EndCooldown()
            if cooldown > 0 then
                self:GetAbility():StartCooldown(cooldown)
            end
        end
    end
end