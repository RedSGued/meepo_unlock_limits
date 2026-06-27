modifier_invoker_emp_lua_cast_cd = modifier_custom_invoker_cooldown
LinkLuaModifier("modifier_invoker_emp_lua_cast_cd", "heroes/invoker/invoker_emp_lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_invoker_emp_lua_thinker", "heroes/invoker/invoker_emp_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_emp_lua_thinker_shard", "heroes/invoker/invoker_emp_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_emp_lua_thinker_shard_pool", "heroes/invoker/invoker_emp_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_invoke_lua:invoker_emp_lua()
    local kv = OrbController:GetAbilityKV("invoker_emp_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_emp_lua_cast_cd")
    if #custom_cd > 0 then
        kv.mana_burned = 50
    end
    CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_emp_lua_thinker", kv, self:GetCaster():GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invoker_emp_lua_cast_cd", {duration = 1})
end

function invoker_invoke_lua:invoker_emp_lua_remenant()
    local kv = OrbController:GetAbilityKV("invoker_emp_lua")
    local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_emp_lua_cast_cd")
    if #custom_cd > 0 then
        kv.mana_burned = 50
    end
    CreateModifierThinker(self:GetCaster(), self, "modifier_invoker_emp_lua_thinker", kv, self:GetCaster():GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
end

modifier_invoker_emp_lua_thinker = class({})

function modifier_invoker_emp_lua_thinker:IsHidden()
	return true
end

function modifier_invoker_emp_lua_thinker:IsPurgable()
	return false
end

function modifier_invoker_emp_lua_thinker:OnCreated( kv )
    if not IsServer() then
        return
    end
    self:SetDuration(kv.delay, true)
	self.burn = kv.mana_burned
	self.radius = kv.area_of_effect
	self.damage_pct = kv.damage_per_mana_pct / 100
	self.restore_pct = kv.self_mana_restore_pct / 100

	self.effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_invoker/invoker_emp.vpcf", PATTACH_WORLDORIGIN, self:GetCaster() )
	ParticleManager:SetParticleControl( self.effect_cast, 0, self:GetParent():GetOrigin() )
	ParticleManager:SetParticleControl( self.effect_cast, 1, Vector( self.radius, 0, 0 ) )

	EmitSoundOnLocationWithCaster( self:GetParent():GetOrigin(), "Hero_Invoker.EMP.Charge", self:GetCaster() )	

    if self:GetCaster():HasShard() and self:GetCaster():GetHeroFacetID() == 4 then
        self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_emp_lua_thinker_shard", {radius = self.radius})
    end
end

function modifier_invoker_emp_lua_thinker:OnDestroy( kv )
	if not IsServer() then
        return
    end
    local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(),self:GetParent():GetOrigin(),nil,self.radius,DOTA_UNIT_TARGET_TEAM_ENEMY,DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,DOTA_UNIT_TARGET_FLAG_MANA_ONLY,0,false)

    local damageTable = {
        -- victim = target,
        attacker = self:GetCaster(),
        -- damage = 500,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self:GetAbility()
    }

    local burned = 0
    for _,enemy in pairs(enemies) do
        local mana_burn = math.min( enemy:GetMana(), self.burn )
        
        damageTable.victim = enemy
        damageTable.damage = mana_burn * self.damage_pct
        ApplyDamage(damageTable)

        if not enemy:IsDebuffImmune() then
            enemy:Script_ReduceMana( mana_burn, self:GetAbility() )
            burned = burned + mana_burn
        end

    end
    self:GetCaster():GiveMana( burned * self.restore_pct )

	ParticleManager:DestroyParticle( self.effect_cast, false )
	ParticleManager:ReleaseParticleIndex( self.effect_cast )

	EmitSoundOnLocationWithCaster( self:GetParent():GetOrigin(), "Hero_Invoker.EMP.Discharge", self:GetCaster() )

    UTIL_Remove( self:GetParent() )
end

modifier_invoker_emp_lua_thinker_shard = class({})

function modifier_invoker_emp_lua_thinker_shard:OnCreated(kv)
    if not IsServer() then return end
    self.radius = kv.radius
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_enigma/enigma_black_hole_scepter.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(particle, 1, Vector(self.radius,1,1))
    self:AddParticle(particle, false, false, -1, false, false)
end

function modifier_invoker_emp_lua_thinker_shard:IsAura()
    return true
end

function modifier_invoker_emp_lua_thinker_shard:GetModifierAura()
    return "modifier_invoker_emp_lua_thinker_shard_pool"
end

function modifier_invoker_emp_lua_thinker_shard:GetAuraRadius()
    return self.radius
end

function modifier_invoker_emp_lua_thinker_shard:GetAuraDuration()
    return 0
end

function modifier_invoker_emp_lua_thinker_shard:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_invoker_emp_lua_thinker_shard:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_invoker_emp_lua_thinker_shard:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
end

modifier_invoker_emp_lua_thinker_shard_pool = class({})

function modifier_invoker_emp_lua_thinker_shard_pool:OnCreated()
    if not IsServer() then return end
    self.center = self:GetAuraOwner():GetAbsOrigin()
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_enigma/enigma_black_hole_scepter_pull_debuff.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(particle, 1, self.center)
    self:AddParticle(particle, false, false, -1, false, false)
    self:StartIntervalThink(FrameTime())
end

function modifier_invoker_emp_lua_thinker_shard_pool:OnIntervalThink()
    if not IsServer() then return end
    local direction = self.center - self:GetParent():GetAbsOrigin()
    direction.z = 0
    direction = direction:Normalized()
    local new_pos = self:GetParent():GetAbsOrigin() + direction * (150 * FrameTime())
    self:GetParent():SetAbsOrigin(new_pos)
end

function modifier_invoker_emp_lua_thinker_shard_pool:OnDestroy()
    if not IsServer() then return end
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
end

function modifier_invoker_emp_lua_thinker_shard_pool:CheckState()
    local state = 
    {
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true
    }
    return state
end