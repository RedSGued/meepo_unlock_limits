LinkLuaModifier("modifier_enno_rotate_of_death", "heroes/enno/enno_rotate_of_death", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_enno_rotate_of_death_debuff", "heroes/enno/enno_rotate_of_death", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_arc_lua", "modifiers/modifier_generic_arc_lua", LUA_MODIFIER_MOTION_BOTH)

enno_rotate_of_death = class({})

function enno_rotate_of_death:Precache(context)
    PrecacheResource( "particle", 'particles/underlords/enno/enno_poison_spin.vpcf', context )
    PrecacheResource( "particle", 'particles/units/heroes/hero_bristleback/bristleback_viscous_nasal_goo_debuff.vpcf', context )
    PrecacheResource( "particle", '', context )
end

function enno_rotate_of_death:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function enno_rotate_of_death:OnSpellStart()
    if not IsServer() then return end
    local point = self:GetCursorPosition()
    local direction = point - self:GetCaster():GetAbsOrigin()
    direction.z = 0
    local length = direction:Length2D()
    direction = direction:Normalized()
    self:GetCaster():SetForwardVector(direction)
    self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_1)
    Timers:CreateTimer(0.1, function()
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_enno_rotate_of_death", {duration = 1.5})
        local arc = self:GetCaster():AddNewModifier( self:GetCaster(), self, "modifier_generic_arc_lua", {
            dir_x = direction.x,
            dir_y = direction.y,
            duration = 0.5,
            distance = length,
            height = 0,
            fix_end = false,
            isStun = true,
            isForward = true,
            --activity = ACT_DOTA_FLAIL,
        })
    end)
end

modifier_enno_rotate_of_death = class({})

function modifier_enno_rotate_of_death:IsHidden() return false end
function modifier_enno_rotate_of_death:IsPurgeException() return false end
function modifier_enno_rotate_of_death:IsPurgable() return false end

function modifier_enno_rotate_of_death:OnCreated()
    if not IsServer() then return end
    self.max_height = 200
    self.current_height = 0
    self.cast_time = 0
    self.jump_active = true
    self.targets = {}
    self.count = 1
    self.effects = {}
    for i=1,6 do
        local point = RotatePosition(self:GetCaster():GetAbsOrigin(), QAngle(0,60*i,0), self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector() * 400)
        local thinker = CreateModifierThinker(self:GetCaster(), self:GetAbility(), "modifier_invulnerable", {}, point, self:GetCaster():GetTeamNumber(), false)
        table.insert(self.effects, thinker)
    end
    self:GetParent():EmitSound("Underlord_Enno.Poison_Spin_Projectiles")
    self:GetParent():EmitSound("Underlord_Enno.Poison_Spin_Spray")
    self:StartIntervalThink(0.2)
end

function modifier_enno_rotate_of_death:OnIntervalThink()
    if not IsServer() then return end
    self:StartIntervalThink(FrameTime())
    self:CastAbilityModifier()

    for i=1,6 do
        local point = RotatePosition(self:GetCaster():GetAbsOrigin(), QAngle(0,60*i,0), self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector() * 400)
        self.effects[i]:SetAbsOrigin(point)
    end
end

function modifier_enno_rotate_of_death:OnDestroy()
    if not IsServer() then return end
    self:GetParent():StopSound("Underlord_Enno.Poison_Spin_Projectiles")
    self:GetParent():StopSound("Underlord_Enno.Poison_Spin_Spray")
    for _, mine in pairs(self.effects) do
        UTIL_Remove(mine)
    end
end

function modifier_enno_rotate_of_death:CastAbilityModifier()
    if not IsServer() then return end

    self.cast_time = self.cast_time + FrameTime()
    if self.cast_time >= 0.05 then
        self.cast_time = 0
        local target = self.effects[self.count]
        self.count = self.count + 1
        if self.count > #self.effects then
            self.count = 1
        end
        local info = 
        {
            Target = target,
            Source = self:GetCaster(),
            Ability = self,	
            EffectName = "particles/underlords/enno/enno_poison_spin.vpcf",
            iMoveSpeed = 1200,
        }
        ProjectileManager:CreateTrackingProjectile(info)
    end

    local targets = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetAbility():GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_DAMAGE_FLAG_NONE, 0, false )
    for _,enemy in pairs(targets) do
        if self.targets[enemy:entindex()] == nil then
            ApplyDamage({victim = enemy, attacker = self:GetCaster(), damage = self:GetAbility():GetSpecialValueFor("base_damage"), damage_type = DAMAGE_TYPE_MAGICAL, ability = self:GetAbility()})
            enemy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_enno_rotate_of_death_debuff", {duration = self:GetAbility():GetSpecialValueFor("duration_debuff") * (1-enemy:GetStatusResistance())})
            self.targets[enemy:entindex()] = true
        end
    end  
end

function modifier_enno_rotate_of_death:CheckState()
    return
    {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_OUT_OF_GAME] = true,
        [MODIFIER_STATE_STUNNED] = true,
    }
end

modifier_enno_rotate_of_death_debuff = class({})

function modifier_enno_rotate_of_death_debuff:OnCreated()
    self.damage_per_second = self:GetAbility():GetSpecialValueFor("damage_per_second")
    self.slow_movespeed = self:GetAbility():GetSpecialValueFor("slow_movespeed")
    self.slow_attackspeed = self:GetAbility():GetSpecialValueFor("slow_attackspeed")
    if not IsServer() then return end
    self:StartIntervalThink(1)
end

function modifier_enno_rotate_of_death_debuff:OnIntervalThink()
    if not IsServer() then return end
    ApplyDamage({victim = self:GetParent(), attacker = self:GetCaster(), damage = self.damage_per_second, damage_type = DAMAGE_TYPE_MAGICAL, ability = self:GetAbility()})
end

function modifier_enno_rotate_of_death_debuff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
    }
end

function modifier_enno_rotate_of_death_debuff:GetModifierMoveSpeedBonus_Percentage()
    return self.slow_movespeed
end

function modifier_enno_rotate_of_death_debuff:GetModifierAttackSpeedBonus_Constant()
    return self.slow_attackspeed
end

function modifier_enno_rotate_of_death_debuff:GetEffectName()
    return "particles/units/heroes/hero_bristleback/bristleback_viscous_nasal_goo_debuff.vpcf"
end