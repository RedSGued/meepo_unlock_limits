LinkLuaModifier("modifier_enigma_black_hole_lua", "heroes/enigma/enigma_black_hole_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_enigma_black_hole_lua_debuff", "heroes/enigma/enigma_black_hole_lua", LUA_MODIFIER_MOTION_BOTH)
LinkLuaModifier("modifier_enigma_black_hole_lua_shard", "heroes/enigma/enigma_black_hole_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_enigma_black_hole_lua_shard_debuff", "heroes/enigma/enigma_black_hole_lua", LUA_MODIFIER_MOTION_NONE)

enigma_black_hole_lua = class({})

function enigma_black_hole_lua:GetAbilityTextureName()
	if self:bIsUpgraded() then
		return "enigma_black_hole_30lvl"
	end
	return "enigma_black_hole"
end

function enigma_black_hole_lua:GetCastRange(vLocation, hTarget)
    if self:bIsUpgraded() then
        return 99999
    end
    return self.BaseClass.GetCastRange(self, vLocation, hTarget)
end

function enigma_black_hole_lua:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function enigma_black_hole_lua:OnSpellStart()
    if not IsServer() then return end
	if self:bIsUpgraded() then
		local c = self:GetCaster():GetAbsOrigin() - self:GetCursorPosition()
		local direction = c:Normalized()
		local len = c:Length2D()
		
		local position = self:GetCursorPosition() + direction * min(len, self.BaseClass.GetCastRange(self, self:GetCursorPosition(), nil))
		FindClearSpaceForUnit(self:GetCaster(), position, true)
	end
    local duration = self:GetSpecialValueFor("duration")
    CreateModifierThinker(self:GetCaster(), self, "modifier_enigma_black_hole_lua", {duration = duration}, self:GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
end

modifier_enigma_black_hole_lua = class({})

function modifier_enigma_black_hole_lua:OnCreated()
    if not IsServer() then return end
    AddFOWViewer(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), self:GetAbility():GetSpecialValueFor("vision_radius"), self:GetDuration(), false)
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    self:GetParent():EmitSound("Hero_Enigma.Black_Hole")

    local particle = ParticleManager:CreateParticle( "particles/units/heroes/hero_enigma/enigma_blackhole.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
    ParticleManager:SetParticleControl( particle, 0, self:GetParent():GetOrigin() )
    self:AddParticle( particle, false, false, -1, false, false  )

    if self:GetCaster():HasScepter() then
        self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_enigma_black_hole_lua_shard", {})
    end

    self:StartIntervalThink(FrameTime())
end

function modifier_enigma_black_hole_lua:OnIntervalThink()
    if not IsServer() then return end
    if not self:GetCaster():IsHero() then return end
    if not self:GetCaster():IsChanneling() then
        self:Destroy()
        return
    end
end

function modifier_enigma_black_hole_lua:OnDestroy()
    if not IsServer() then return end
    self:GetParent():StopSound("Hero_Enigma.Black_Hole")
    self:GetParent():EmitSound("Hero_Enigma.Black_Hole.Stop")
    UTIL_Remove( self:GetParent() )
end

function modifier_enigma_black_hole_lua:IsAura()
    return true
end

function modifier_enigma_black_hole_lua:GetModifierAura()
    return "modifier_enigma_black_hole_lua_debuff"
end

function modifier_enigma_black_hole_lua:GetAuraRadius()
    return self.radius
end

function modifier_enigma_black_hole_lua:GetAuraDuration()
    return 0
end

function modifier_enigma_black_hole_lua:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_enigma_black_hole_lua:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_enigma_black_hole_lua:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
end

modifier_enigma_black_hole_lua_debuff = class({})

function modifier_enigma_black_hole_lua_debuff:OnCreated()
    if not IsServer() then return end
    self.interval_damage = 0
    self.center = self:GetAuraOwner():GetAbsOrigin()
    self.pull_speed = self:GetAbility():GetSpecialValueFor( "pull_speed" )
    self.rotate_speed = self:GetAbility():GetSpecialValueFor( "pull_rotate_speed" )
    if self:ApplyHorizontalMotionController() == false then
        self:Destroy()
    end
    self:StartIntervalThink(FrameTime())
end

function modifier_enigma_black_hole_lua_debuff:OnIntervalThink()
    if not IsServer() then return end
    self.interval_damage = self.interval_damage + FrameTime()
    if self.interval_damage >= 1 then
        local damage = self:GetAbility():GetSpecialValueFor("damage")
        if self:GetCaster():HasScepter() then
            damage = damage + ( self:GetCaster():GetMaxHealth() / 100 * self:GetAbility():GetSpecialValueFor("scepter_pct_damage"))
        end
        ApplyDamage({ victim = self:GetParent(), attacker = self:GetCaster(), damage = damage, damage_type = self:GetAbility():GetAbilityDamageType(), ability = self:GetAbility() })
        self.interval_damage = 0
    end
end

function modifier_enigma_black_hole_lua_debuff:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION_RATE,
    }
    return funcs
end
  
function modifier_enigma_black_hole_lua_debuff:GetOverrideAnimation()
    return ACT_DOTA_FLAIL
end

function modifier_enigma_black_hole_lua_debuff:GetOverrideAnimationRate()
    return self:GetAbility():GetSpecialValueFor("animation_rate")
end

function modifier_enigma_black_hole_lua_debuff:CheckState()
    local state = 
    {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
    }
    return state
end

function modifier_enigma_black_hole_lua_debuff:OnDestroy()
    if not IsServer() then return end
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
    self:GetParent():InterruptMotionControllers( true )
end

function modifier_enigma_black_hole_lua_debuff:UpdateHorizontalMotion( me, dt )
    local pos = self:GetParent():GetAbsOrigin()
    local thinker_pos = self.center
    local next_pos = GetGroundPosition(RotatePosition(thinker_pos, QAngle(0,0.5,0), pos), self:GetParent())
    local distance = CalcDistanceBetweenEntityOBB(self:GetParent(), self:GetAuraOwner())
    if distance > 20 then
        next_pos = GetGroundPosition((next_pos + (thinker_pos - next_pos):Normalized() * 1), self:GetParent())
    end
    self:GetParent():SetAbsOrigin(next_pos)
end

function modifier_enigma_black_hole_lua_debuff:OnHorizontalMotionInterrupted()
    self:Destroy()
end

modifier_enigma_black_hole_lua_shard = class({})

function modifier_enigma_black_hole_lua_shard:OnCreated()
    if not IsServer() then return end
    self.radius = self:GetAbility():GetSpecialValueFor("scepter_radius")
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_enigma/enigma_black_hole_scepter.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(particle, 1, Vector(self.radius,1,1))
    self:AddParticle(particle, false, false, -1, false, false)
end

function modifier_enigma_black_hole_lua_shard:IsAura()
    return true
end

function modifier_enigma_black_hole_lua_shard:GetModifierAura()
    return "modifier_enigma_black_hole_lua_shard_debuff"
end

function modifier_enigma_black_hole_lua_shard:GetAuraRadius()
    return self.radius
end

function modifier_enigma_black_hole_lua_shard:GetAuraDuration()
    return 0
end

function modifier_enigma_black_hole_lua_shard:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_enigma_black_hole_lua_shard:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_enigma_black_hole_lua_shard:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
end

modifier_enigma_black_hole_lua_shard_debuff = class({})

function modifier_enigma_black_hole_lua_shard_debuff:OnCreated()
    if not IsServer() then return end
    local scepter_pull_rotate_speed = self:GetAbility():GetSpecialValueFor("scepter_pull_rotate_speed")
    self.center = self:GetAuraOwner():GetAbsOrigin()
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_enigma/enigma_black_hole_scepter_pull_debuff.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(particle, 1, self.center)
    self:AddParticle(particle, false, false, -1, false, false)
    self:StartIntervalThink(FrameTime())
end

function modifier_enigma_black_hole_lua_shard_debuff:OnIntervalThink()
    if not IsServer() then return end
    if self:GetParent():HasModifier("modifier_enigma_black_hole_lua_debuff") then return end
    local direction = self.center - self:GetParent():GetAbsOrigin()
    direction.z = 0
    direction = direction:Normalized()
    local scepter_drag_speed = self:GetAbility():GetSpecialValueFor("scepter_drag_speed")
    local new_pos = self:GetParent():GetAbsOrigin() + direction * (scepter_drag_speed * FrameTime())
    self:GetParent():SetAbsOrigin(new_pos)
end

function modifier_enigma_black_hole_lua_shard_debuff:OnDestroy()
    if not IsServer() then return end
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
end

function modifier_enigma_black_hole_lua_shard_debuff:CheckState()
    local state = 
    {
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true
    }
    return state
end