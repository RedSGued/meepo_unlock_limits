
LinkLuaModifier("modifier_morphling_boss_tidal_wave_buff", "heroes/aghanim/aghanim_waves_storm", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_morphling_boss_tidal_wave_debuff", "heroes/aghanim/aghanim_waves_storm", LUA_MODIFIER_MOTION_NONE )

aghanim_waves_storm = class({})

aghanim_waves_storm.Projectiles = {}
aghanim_waves_storm.Enemies = {}

function aghanim_waves_storm:Precache(context)
    PrecacheResource("particle", "particles/act_2/siltbreaker_channel.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_tidehunter/tidehunter_gush_upgrade.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_tidehunter.vsndevts", context)
end

function aghanim_waves_storm:OnSpellStart()
    if not IsServer() then return end
    if self:GetCaster():HasScepter() then
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_aghanim_invul_scepter", {})
    end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_morphling_boss_tidal_wave_buff", {})
end

modifier_morphling_boss_tidal_wave_buff = class({})

function modifier_morphling_boss_tidal_wave_buff:IsHidden()
    return true
end

function modifier_morphling_boss_tidal_wave_buff:IsPurgable()
    return false
end

function modifier_morphling_boss_tidal_wave_buff:GetActivityTranslationModifiers( params )
    return "channelling"
end

function modifier_morphling_boss_tidal_wave_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
        MODIFIER_PROPERTY_DISABLE_TURNING,
    }
end

function modifier_morphling_boss_tidal_wave_buff:GetOverrideAnimation()
    return ACT_DOTA_CAST_ABILITY_6
end

function modifier_morphling_boss_tidal_wave_buff:GetModifierDisableTurning() 
    return 1
end 

function modifier_morphling_boss_tidal_wave_buff:CheckState() 
    return 
    {
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_MUTED] = true,
    }
end

function modifier_morphling_boss_tidal_wave_buff:OnCreated( kv )
    if not IsServer() then return end
    MeepoBossMode:AddedOrdersModifier(self)
    self.direction_wave = self:GetCaster():GetForwardVector()
    self.projectile_speed = 1000
    self.projectile_radius = 180
    self.cast_range = 1500
    self.tick_interval = 1
    self.pulses = math.min(self:GetAbility():GetSpecialValueFor("count"), 40)
    self.pulse_width = 100
    self.bOffset = false
    self.nChannelFX = ParticleManager:CreateParticle( "particles/act_2/siltbreaker_channel.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
    self:AddParticle(self.nChannelFX, false, false, -1, false, false)
    self:StartIntervalThink( 5 / self.pulses )

    local aghanim_bath_bubble = self:GetCaster():FindAbilityByName("aghanim_bath_bubble")
    if aghanim_bath_bubble then
        aghanim_bath_bubble:SetActivated(false)
    end
    local aghanim_puddle = self:GetCaster():FindAbilityByName("aghanim_puddle")
    if aghanim_puddle then
        aghanim_puddle:SetActivated(false)
    end
    local aghanim_water_ray = self:GetCaster():FindAbilityByName("aghanim_water_ray")
    if aghanim_water_ray then
        aghanim_water_ray:SetActivated(false)
    end
    local aghanim_water_ray_stop = self:GetCaster():FindAbilityByName("aghanim_water_ray_stop")
    if aghanim_water_ray_stop then
        aghanim_water_ray_stop:SetActivated(false)
    end
    local aghanim_bath_bubble_lop = self:GetCaster():FindAbilityByName("aghanim_bath_bubble_lop")
    if aghanim_bath_bubble_lop then
        aghanim_bath_bubble_lop:SetActivated(false)
    end
    local aghanim_waves_storm = self:GetCaster():FindAbilityByName("aghanim_waves_storm")
    if aghanim_waves_storm then
        aghanim_waves_storm:SetActivated(false)
    end
end

function modifier_morphling_boss_tidal_wave_buff:OnDestroy( kv )
    if not IsServer() then return end
    local aghanim_bath_bubble = self:GetCaster():FindAbilityByName("aghanim_bath_bubble")
    if aghanim_bath_bubble then
        aghanim_bath_bubble:SetActivated(true)
    end
    local aghanim_puddle = self:GetCaster():FindAbilityByName("aghanim_puddle")
    if aghanim_puddle then
        aghanim_puddle:SetActivated(true)
    end
    local aghanim_water_ray = self:GetCaster():FindAbilityByName("aghanim_water_ray")
    if aghanim_water_ray then
        aghanim_water_ray:SetActivated(true)
    end
    local aghanim_water_ray_stop = self:GetCaster():FindAbilityByName("aghanim_water_ray_stop")
    if aghanim_water_ray_stop then
        aghanim_water_ray_stop:SetActivated(true)
    end
    local aghanim_bath_bubble_lop = self:GetCaster():FindAbilityByName("aghanim_bath_bubble_lop")
    if aghanim_bath_bubble_lop then
        aghanim_bath_bubble_lop:SetActivated(true)
    end
    local aghanim_waves_storm = self:GetCaster():FindAbilityByName("aghanim_waves_storm")
    if aghanim_waves_storm then
        aghanim_waves_storm:SetActivated(true)
    end

    self:GetCaster():RemoveModifierByName("modifier_aghanim_invul_scepter")

    self:GetCaster():RemoveModifierByName("modifier_morphling_boss_tidal_wave_buff")

    local modifier_aghanim_change_style_main_bath = self:GetCaster():FindModifierByName("modifier_aghanim_change_style_main_bath")
    if modifier_aghanim_change_style_main_bath then
        modifier_aghanim_change_style_main_bath.cooldown = #self:GetAbility().Enemies
    end

    self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_remove_aghanim_styles_add", {duration = 0.5})
    
    self:GetAbility().Enemies = {}
end

function modifier_morphling_boss_tidal_wave_buff:OnIntervalThink()
    if not IsServer() then return end
    local angle = QAngle( 0, 0, 0 )
    local nOffset = 0

    if self.pulses <= 0 then
        self:Destroy()
        self:GetCaster():Interrupt() 
        return 
    end

    if self:GetParent():IsStunned() or self:GetParent():IsSilenced() then
        self:Destroy()
        self:GetCaster():Interrupt() 
        return 
    end

    self.pulses = self.pulses - 1

    local info = 
    {
        EffectName = "particles/units/heroes/hero_tidehunter/tidehunter_gush_upgrade.vpcf", 
        Ability = self:GetAbility(),
        vSpawnOrigin = self:GetCaster():GetOrigin(), 
        fStartRadius = self.projectile_radius,
        fEndRadius = self.projectile_radius,
        fDistance = self.cast_range,
        Source = self:GetCaster(),
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_BOTH,
        iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        vVelocity = self.direction_wave * self.projectile_speed,
        bProvidesVision = true,
        iVisionRadius = self.projectile_radius,
        iVisionTeamNumber = self:GetParent():GetTeamNumber(),
    }

    local proj = {}
    proj.handle = ProjectileManager:CreateLinearProjectile( info )
    table.insert( self:GetAbility().Projectiles, proj )
    self:GetCaster():EmitSound("Ability.GushCast")
end

function aghanim_waves_storm:OnProjectileHitHandle( hTarget, vLocation, nProjectileHandle )
    if not IsServer() then return end

    if hTarget ~= nil and hTarget ~= self:GetCaster() then
        local projectile_radius = 100

        local damage = self:GetSpecialValueFor("damage")
        local heal = self:GetSpecialValueFor("heal")
        local base_num = self:GetSpecialValueFor("base_num")

        if hTarget:GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
            local damageInfo =
            {
                victim = hTarget,
                attacker = self:GetCaster(),
                damage = (damage / 100 * hTarget:GetMaxHealth()) + base_num,
                damage_type = DAMAGE_TYPE_PURE,
                ability = self,
            }
            ApplyDamage( damageInfo )

            local modifier_morphling_boss_tidal_wave_debuff = hTarget:AddNewModifier(self:GetCaster(), self, "modifier_morphling_boss_tidal_wave_debuff", {duration = self:GetSpecialValueFor("duration")})
            if modifier_morphling_boss_tidal_wave_debuff then
                modifier_morphling_boss_tidal_wave_debuff:SetStackCount(modifier_morphling_boss_tidal_wave_debuff:GetStackCount() + 1)
            end

            if self.Enemies[hTarget:entindex()] == nil then
                self.Enemies[hTarget:entindex()] = true
            end
        else
            hTarget:Heal((hTarget:GetMaxHealth() / 100 * heal) + base_num, self)
        end

        local dir = hTarget:GetAbsOrigin() - vLocation
        dir.z = 0
        dir = dir:Normalized()

        local knockback = hTarget:AddNewModifier(
        self:GetCaster(),
            nil,
            "modifier_generic_knockback_lua_aghanim",
            {
                direction_x = dir.x,
                direction_y = dir.y,
                distance = 50,
                height = 0,
                duration = 0.2,
            }
        )

        hTarget:EmitSound("Ability.GushImpact")
    end

    local projectile = nil
    for _, proj in pairs( self.Projectiles ) do
        if proj ~= nil and proj.handle == nProjectileHandle then
            projectile = proj
        end
    end

    return false
end

function modifier_morphling_boss_tidal_wave_buff:OnOrder( params )
    if not IsServer() then return end

    if params.unit == self:GetParent() then
        local validMoveOrders =
        {
            [DOTA_UNIT_ORDER_ATTACK_TARGET] = true,
            [DOTA_UNIT_ORDER_MOVE_TO_TARGET] = true,
            [DOTA_UNIT_ORDER_MOVE_TO_POSITION] = true,
            [DOTA_UNIT_ORDER_ATTACK_MOVE] = true,
            [DOTA_UNIT_ORDER_PICKUP_ITEM] = true,
            [DOTA_UNIT_ORDER_PICKUP_RUNE] = true,
        }

        if validMoveOrders[params.order_type] then
            local vTargetPos = params.new_pos
            if params.target ~= nil and params.target:IsNull() == false then
                vTargetPos = params.target:GetAbsOrigin()
            end

            local direction = vTargetPos - self:GetCaster():GetAbsOrigin()
            direction.z = 0
            local distance = direction:Length2D()
            direction = direction:Normalized()

            self.direction_wave = direction
        end
    end
end

modifier_morphling_boss_tidal_wave_debuff = class({})

function modifier_morphling_boss_tidal_wave_debuff:GetTexture()
    return "aghanim_waves_storm"
end

function modifier_morphling_boss_tidal_wave_debuff:OnCreated()
    self.slow = self:GetAbility():GetSpecialValueFor("slow")
end

function modifier_morphling_boss_tidal_wave_debuff:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_morphling_boss_tidal_wave_debuff:GetModifierMoveSpeedBonus_Percentage()
    return self.slow * self:GetStackCount()
end
