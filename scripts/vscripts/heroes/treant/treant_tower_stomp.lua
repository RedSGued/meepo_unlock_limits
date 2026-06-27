LinkLuaModifier("modifier_treant_tower_stomp", "heroes/treant/treant_tower_stomp", LUA_MODIFIER_MOTION_NONE)

treant_tower_stomp = class({})

function treant_tower_stomp:OnSpellStart()
    if not IsServer() then return end
    local root_duration = self:GetSpecialValueFor("root_duration")
    local damage = self:GetSpecialValueFor("damage")
    local radius = self:GetSpecialValueFor("radius")
    local point = self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector() * 200
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), point, nil, self:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
    for _, target in ipairs(units) do
        ApplyDamage({victim = target, attacker = self:GetCaster(), damage = damage, damage_type = DAMAGE_TYPE_MAGICAL})
        target:AddNewModifier(self:GetCaster(), self, "modifier_treant_tower_stomp", {duration = root_duration * (1 - target:GetStatusResistance())})
    end

    local point_attachment = self:GetCaster():GetAttachmentOrigin(self:GetCaster():ScriptLookupAttachment("attach_hoof"))
    point_attachment = GetGroundPosition(point_attachment, nil)

    local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_centaur/centaur_warstomp.vpcf", PATTACH_WORLDORIGIN, self:GetCaster() )
	ParticleManager:SetParticleControl( effect_cast, 0, point_attachment )
	ParticleManager:SetParticleControl( effect_cast, 1, Vector(radius, radius, radius) )
	ParticleManager:SetParticleControlEnt( effect_cast, 2, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hoof", self:GetCaster():GetOrigin(), true )
	ParticleManager:ReleaseParticleIndex( effect_cast )
    self:GetCaster():EmitSound("Hero_Centaur.HoofStomp")
end

modifier_treant_tower_stomp = class({})
function modifier_treant_tower_stomp:IsPurgable() return false end
function modifier_treant_tower_stomp:CheckState() return 
    {
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_DISARMED] = true
    } 
end