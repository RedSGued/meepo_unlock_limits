LinkLuaModifier( "modifier_hobgen_flame_explode", "heroes/hobgen/hobgen_flame_explode.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_hobgen_friendly_fire_thinker", "heroes/hobgen/hobgen_friendly_fire", LUA_MODIFIER_MOTION_NONE)

hobgen_flame_explode = class({})

function hobgen_flame_explode:OnOwnerDied()
	local pos = self:GetCaster():GetAbsOrigin()
	local radius = self:GetSpecialValueFor("radius")
	local info = {
		-- Target = target,
        iMoveSpeed = 600,
		Source = self:GetCaster(),
		Ability = self,	
		
		EffectName = "particles/hobgen/airstrike/airstrike.vpcf",
		iMoveSpeed = 700,
		bDodgeable = false,
	
		vSourceLoc = self:GetCaster():GetOrigin(),

		bDrawsOnMinimap = false,
		bVisibleToEnemies = true,
		bProvidesVision = true,
		iVisionRadius = projectile_vision,
		iVisionTeamNumber = self:GetCaster():GetTeamNumber()
	}
	for i=1,3 do
		local target = CreateModifierThinker(self:GetCaster(), self, "modifier_hobgen_friendly_fire_thinker", {}, pos + RandomVector(radius), self:GetCaster():GetTeamNumber(), false)
		info.Target = target
		ProjectileManager:CreateTrackingProjectile(info)
	end
end

function hobgen_flame_explode:OnProjectileHit(hTarget, vLocation)
    if hTarget ~= nil then
        local pcf = ParticleManager:CreateParticle("particles/underlords/hobgen/hobgen_kaboom.vpcf", PATTACH_POINT_FOLLOW, hTarget)
        ParticleManager:ReleaseParticleIndex(pcf)
        EmitSoundOnLocationWithCaster(hTarget:GetAbsOrigin(), "Underlord_Hobgen.Explosivo.Cast", self:GetCaster())
        local damage = self:GetSpecialValueFor("damage") / 3
        local normal_duration = self:GetSpecialValueFor("duration")
        local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), hTarget:GetAbsOrigin(), nil, self:GetSpecialValueFor("radius"),  DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
        for _,unit in pairs(units) do
            if unit:GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
                ApplyDamage({
                    victim = unit,
                    attacker = self:GetCaster(),
                    damage = damage,
                    damage_type = DAMAGE_TYPE_MAGICAL,
                    damage_flags = 0,
                    ability = self
                })
                local duration = normal_duration * (1 - unit:GetStatusResistance())
                unit:AddNewModifier(self:GetCaster(), self, "modifier_hobgen_friendly_fire_slow", {duration = duration})
            elseif unit ~= self:GetCaster() then
                ApplyDamage({
                    victim = unit,
                    attacker = self:GetCaster(),
                    damage = damage / 2,
                    damage_type = DAMAGE_TYPE_MAGICAL,
                    damage_flags = 0,
                    ability = self
                })
                local duration = normal_duration * (1 - unit:GetStatusResistance())
                unit:AddNewModifier(self:GetCaster(), self, "modifier_hobgen_friendly_fire_slow", {duration = duration})
            end
        end
        UTIL_Remove(hTarget)
    end
end