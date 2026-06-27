ogre_magi_unrefined_fireblast_custom = class({})

function ogre_magi_unrefined_fireblast_custom:Precache( context )
    PrecacheResource( "particle", "particles/units/heroes/hero_ogre_magi/ogre_magi_unr_fireblast.vpcf", context )
end

function ogre_magi_unrefined_fireblast_custom:OnSpellStart(new_target, dumb)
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

function ogre_magi_unrefined_fireblast_custom:StunTarget(target)
    local duration = self:GetSpecialValueFor( "stun_duration" )
	local damage = self:GetSpecialValueFor( "base_damage" ) + self:GetSpecialValueFor("str_multiplier") * self:GetCaster():GetStrength()
    ApplyDamage( { victim = target, attacker = self:GetCaster(), damage = damage, damage_type = self:GetAbilityDamageType(), ability = self } )
	target:AddNewModifier( self:GetCaster(), self,  "modifier_stunned",  {duration = duration * (1-target:GetStatusResistance())})
    local particle = ParticleManager:CreateParticle( "particles/units/heroes/hero_ogre_magi/ogre_magi_unr_fireblast.vpcf", PATTACH_ABSORIGIN_FOLLOW, target )
	ParticleManager:SetParticleControlEnt( particle, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
	ParticleManager:SetParticleControl( particle, 1, target:GetOrigin() )
	ParticleManager:ReleaseParticleIndex( particle )
	target:EmitSound("Hero_OgreMagi.Fireblast.Target")
end