pudge_dismember_lua = class({})

function pudge_dismember_lua:OnStolen(hSourceAbility)
    if hSourceAbility:GetAbilityName() == "pudge_dismember_lua" then
        self.dismember = self:GetCaster():AddAbility("pudge_dismember")
        self.dismember:SetHidden(true)
    end
end

function pudge_dismember_lua:OnUnStolen()
    if self.dismember then
        self:GetCaster():RemoveAbilityByHandle(self.dismember)
    end
end

function pudge_dismember_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "pudge_dismember_30lvl"
    end
    return "pudge_dismember"
end

function pudge_dismember_lua:Spawn()
	if not IsServer() then
		return
	end
	Timers:CreateTimer(0.1,function()
        if not self:IsStolen() then
            self.dismember = self:GetCaster():AddAbility("pudge_dismember")
            self.dismember:SetStealable(false)
            self.dismember:SetActivated(false)
        end
	end)
end

function pudge_dismember_lua:CastFilterResultTarget(target)
	-- if self:GetCaster():HasShard() and target:IsRealHero() then
	-- 	return UnitFilter(target, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO, 0, self:GetCaster():GetTeamNumber())
	-- end
	return UnitFilter(target, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, self:GetCaster():GetTeamNumber())
end

function pudge_dismember_lua:GetChannelTime()
	return 0 
end

function pudge_dismember_lua:GetCastRange(vLocation, hTarget)
	if self:bIsUpgraded() then
		return 1800
	end
	return self.BaseClass.GetCastRange(self, vLocation, hTarget)
end

function pudge_dismember_lua:GetCastAnimation()
    if self:bIsUpgraded() then
        return ACT_DOTA_ATTACK
    end
end

function pudge_dismember_lua:OnUpgrade()
	if not IsServer() then
		return
	end
	self.dismember:SetLevel(self:GetLevel())
end

function pudge_dismember_lua:OnSpellStart()
    local target = self:GetCursorTarget()
    if target:TriggerSpellAbsorb(self) then return end
	if not self:bIsUpgraded() then
        self.dismember:SetActivated(true)
        self:GetCaster():CastAbilityOnTarget(self:GetCursorTarget(), self.dismember, -1)
        Timers:CreateTimer(FrameTime(), function()
            if not self:GetCaster():IsChanneling() then
                print("ability deactivate")
                self.dismember:SetActivated(false)
                return 
            end
            return FrameTime()
        end)
	else
        self:GetCaster():EmitSound("Hero_Pudge.PreAttack")
		local projectile = ProjectileManager:CreateTrackingProjectile({
			Target = self:GetCursorTarget(),
			Source = self:GetCaster(),
			Ability = self,
			iMoveSpeed = 1200,
			bDodgeable = true,
		})
        local target = self:GetCursorTarget()
        local direction = (target:GetAbsOrigin() - ProjectileManager:GetTrackingProjectileLocation(projectile))
        direction.z = 0
        direction = direction:Normalized()
        local particle = ParticleManager:CreateParticle("particles/pudge_a/pudge_a.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(particle, 0, ProjectileManager:GetTrackingProjectileLocation(projectile))
        ParticleManager:SetParticleControlTransformForward( particle, 0, ProjectileManager:GetTrackingProjectileLocation(projectile), direction )
        Timers:CreateTimer(0, function()
            if ProjectileManager:IsValidProjectile(projectile) then
                direction = (target:GetAbsOrigin() - ProjectileManager:GetTrackingProjectileLocation(projectile))
                direction.z = 0
                direction = direction:Normalized()
                if particle then
                    ParticleManager:SetParticleControl(particle, 0, ProjectileManager:GetTrackingProjectileLocation(projectile))
                    ParticleManager:SetParticleControlTransformForward( particle, 0, ProjectileManager:GetTrackingProjectileLocation(projectile), direction )
                end
            else
                if particle then
                    ParticleManager:DestroyParticle(particle, false)
                    ParticleManager:ReleaseParticleIndex(particle)
                end
            end
            return 0.01
        end)
	end
end

function pudge_dismember_lua:OnProjectileHit_ExtraData(target, location, ExtraData)
	if target ~= nil then
		if target:IsAlive() then
            if target:TriggerSpellAbsorb(self) then return end
            self.dismember:SetActivated(false)
			local modifier = target:AddNewModifier(self:GetCaster(), self.dismember, "modifier_pudge_dismember", {duration = self.dismember:GetSpecialValueFor("AbilityChannelTime") * (1 - target:GetStatusResistance())})
            if modifier then
                local pfx = ParticleManager:CreateParticle("particles/econ/items/pudge/pudge_arcana/pudge_arcana_dismember_default.vpcf", PATTACH_ABSORIGIN, target)
                ParticleManager:SetParticleControl(pfx, 1, target:GetAbsOrigin())
                ParticleManager:SetParticleControl(pfx, 8, Vector(1, 1, 1))
                ParticleManager:SetParticleControl(pfx, 15, Vector(253, 144, 63))
                modifier:AddParticle(pfx, false, false, -1, false, false)
            end
		end
	end
end