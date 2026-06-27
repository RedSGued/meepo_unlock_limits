bristleback_hairball_lua = class({})

function bristleback_hairball_lua:GetAOERadius() 
	return self:GetSpecialValueFor("radius")
end

function bristleback_hairball_lua:OnSpellStart()
	if not IsServer() then return end
	self:GetCaster():EmitSound("Hero_Bristleback.Hairball.Cast")
	local projectile =
    {
        Ability              = self,
        EffectName           = "particles/units/heroes/hero_bristleback/bristleback_hairball.vpcf",
        vSpawnOrigin        = self:GetCaster():GetAttachmentOrigin(self:GetCaster():ScriptLookupAttachment("attach_hitloc")),
        fDistance            = (self:GetCursorPosition() - self:GetCaster():GetAbsOrigin()):Length2D(),
        fStartRadius        = 0,
        fEndRadius            = 0,
        Source                = self:GetCaster(),
        bHasFrontalCone        = false,
        bReplaceExisting    = false,
        iUnitTargetTeam        = DOTA_UNIT_TARGET_TEAM_NONE,
        iUnitTargetFlags    = DOTA_UNIT_TARGET_FLAG_NONE,
        iUnitTargetType        = DOTA_UNIT_TARGET_NONE,
        fExpireTime         = GameRules:GetGameTime() + 5.0,
        bDeleteOnHit        = false,
        vVelocity            = (self:GetCursorPosition() - self:GetCaster():GetAbsOrigin()):Normalized()*self:GetSpecialValueFor("projectile_speed")*(Vector(1,1,0)),
        bProvidesVision        = false,
    }
    ProjectileManager:CreateLinearProjectile(projectile)
    self.bristleback_warpath_lua = self:GetCaster():FindAbilityByName("bristleback_warpath_lua")
	if not ignore_warpath and self.bristleback_warpath_lua:GetLevel() > 0 then
		self.bristleback_warpath_lua:AddStack()
	end
end

function bristleback_hairball_lua:OnProjectileHit(hTarget, vLocation)
	if not IsServer() then return end
	local goo = self:GetCaster():FindAbilityByName("bristleback_viscous_nasal_goo_lua")
	local spray = self:GetCaster():FindAbilityByName("bristleback_quill_spray_lua")

	if goo and goo:IsTrained() then 
		local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), vLocation, nil, self:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, FIND_ANY_ORDER, false)
		for _,enemy in ipairs(enemies) do
			goo:OnSpellStart(enemy, true, vLocation)
			goo:OnSpellStart(enemy, true, vLocation)
            spray:ApplyMod(enemy)
        end
	end
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_bristleback/bristleback_quill_spray.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, vLocation)
	ParticleManager:ReleaseParticleIndex(particle)
    EmitSoundOnLocationWithCaster(vLocation, "Hero_Bristleback.QuillSpray.Cast", self:GetCaster())
end