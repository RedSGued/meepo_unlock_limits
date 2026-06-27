LinkLuaModifier( "modifier_enno_attack_passive_passive", "heroes/enno/enno_attack_passive", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_enno_attack_debuff", "heroes/enno/enno_attack_passive", LUA_MODIFIER_MOTION_NONE )

enno_attack_passive = class({})

function enno_attack_passive:Precache(context)
    PrecacheResource( "particle", 'particles/underlords/enno/enno_all_out_attack_rope_character.vpcf', context )
    PrecacheResource( "particle", 'particles/underlords/enno/enno_all_out_attack_character.vpcf', context )
    PrecacheResource( "particle", 'particles/hoodwink_swing_debuff2hoodwink_swing_debuff.vpcf', context )
    PrecacheResource( "particle", '', context )
end

function enno_attack_passive:GetIntrinsicModifierName()
    return "modifier_enno_attack_passive_passive"
end

function enno_attack_passive:GetCastRange(vLocation, hTarget)
    return self:GetCaster():Script_GetAttackRange() + 50
end

function enno_attack_passive:OnUpgrade()
    if not IsServer() then return end
    if self and self:GetLevel() == 1 then
        self:ToggleAutoCast()
    end
end

function enno_attack_passive:OnOrbImpact( params, mark )
    local target = params.target
    if not IsServer() then return end
    if target:IsBuilding() then
        return
    end
    self:UseResources(true, false, false, true)
    target:AddNewModifier(self:GetCaster(), self, "modifier_enno_attack_debuff", {duration = self:GetSpecialValueFor("stun_duration") * (1 - target:GetStatusResistance())})
end

modifier_enno_attack_passive_passive = class({})

function modifier_enno_attack_passive_passive:IsHidden()
    return true
end

function modifier_enno_attack_passive_passive:IsDebuff()
    return false
end

function modifier_enno_attack_passive_passive:IsPurgable()
    return false
end

function modifier_enno_attack_passive_passive:GetAttributes()
    return MODIFIER_ATTRIBUTE_PERMANENT
end

function modifier_enno_attack_passive_passive:OnCreated( kv )
    self.ability = self:GetAbility()
    self.cast = false
    self.records = {}
    if not IsServer() then return end
    MeepoBossMode:AddedOrdersModifier(self)
end

function modifier_enno_attack_passive_passive:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_EVENT_ON_ATTACK,
        MODIFIER_EVENT_ON_ATTACK_FAIL,
        MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
        MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
        MODIFIER_PROPERTY_PROJECTILE_NAME,
        MODIFIER_EVENT_ON_ATTACK_START,
    }
    return funcs
end

function modifier_enno_attack_passive_passive:OnAttack( params )
    if params.attacker~=self:GetParent() then return end
    if self:ShouldLaunch( params.target ) then
        self.records[params.record] = true
        if self.ability.OnOrbFire then self.ability:OnOrbFire( params ) end
    end
    self.cast = false
end

function modifier_enno_attack_passive_passive:OnAttackStart(params)
    if params.attacker~=self:GetParent() then return end
end

function modifier_enno_attack_passive_passive:GetModifierProcAttack_Feedback( params )
    if self.records[params.record] then
        if self.ability.OnOrbImpact then self.ability:OnOrbImpact( params ) end
    end
end

function modifier_enno_attack_passive_passive:OnAttackFail( params )
    if self.records[params.record] then
        if self.ability.OnOrbFail then self.ability:OnOrbFail( params ) end
    end
end

function modifier_enno_attack_passive_passive:OnAttackRecordDestroy( params )
    self.records[params.record] = nil
end

function modifier_enno_attack_passive_passive:OnOrder( params )
    if params.unit~=self:GetParent() then return end

    if params.ability then
        if params.ability==self:GetAbility() then
            self.cast = true
            return
        end
        local pass = false
        local behavior = params.ability:GetBehaviorInt()
        if self:FlagExist( behavior, DOTA_ABILITY_BEHAVIOR_DONT_CANCEL_CHANNEL ) or 
            self:FlagExist( behavior, DOTA_ABILITY_BEHAVIOR_DONT_CANCEL_MOVEMENT ) or
            self:FlagExist( behavior, DOTA_ABILITY_BEHAVIOR_IGNORE_CHANNEL )
        then
            local pass = true -- do nothing
        end

        if self.cast and (not pass) then
            self.cast = false
        end
    else
        if self.cast then
            if self:FlagExist( params.order_type, DOTA_UNIT_ORDER_MOVE_TO_POSITION ) or
                self:FlagExist( params.order_type, DOTA_UNIT_ORDER_MOVE_TO_TARGET ) or
                self:FlagExist( params.order_type, DOTA_UNIT_ORDER_ATTACK_MOVE ) or
                self:FlagExist( params.order_type, DOTA_UNIT_ORDER_ATTACK_TARGET ) or
                self:FlagExist( params.order_type, DOTA_UNIT_ORDER_STOP ) or
                self:FlagExist( params.order_type, DOTA_UNIT_ORDER_HOLD_POSITION )
            then
                self.cast = false
            end
        end
    end
end

function modifier_enno_attack_passive_passive:ShouldLaunch( target )
    if self.ability:GetAutoCastState() then
        if self.ability.CastFilterResultTarget~=CDOTA_Ability_Lua.CastFilterResultTarget then
            if self.ability:CastFilterResultTarget( target )==UF_SUCCESS then
                self.cast = true
            end
        else
            local nResult = UnitFilter(
                target,
                self.ability:GetAbilityTargetTeam(),
                self.ability:GetAbilityTargetType(),
                self.ability:GetAbilityTargetFlags(),
                self:GetCaster():GetTeamNumber()
            )
            if nResult == UF_SUCCESS then
                self.cast = true
            end
        end
    end

    if self.cast and self.ability:IsFullyCastable() and (not self:GetParent():IsSilenced()) then
        return true
    end

    return false
end

function modifier_enno_attack_passive_passive:FlagExist(a,b)
    local p,c,d=1,0,b
    while a>0 and b>0 do
        local ra,rb=a%2,b%2
        if ra+rb>1 then c=c+p end
        a,b,p=(a-ra)/2,(b-rb)/2,p*2
    end
    return c==d
end

modifier_enno_attack_debuff = class({})
function modifier_enno_attack_debuff:IsPurgable() return false end
function modifier_enno_attack_debuff:IsPurgeException() return false end
function modifier_enno_attack_debuff:OnCreated()
    self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
    if not IsServer() then return end

    local thinker = CreateModifierThinker(self:GetCaster(), self:GetAbility(), "modifier_invulnerable", {duration = self:GetDuration()}, self:GetParent():GetAbsOrigin(), self:GetCaster():GetTeamNumber(), false)

    local swings = ParticleManager:CreateParticle("particles/underlords/enno/enno_all_out_attack_rope_character.vpcf", PATTACH_ABSORIGIN_FOLLOW, thinker)
    ParticleManager:SetParticleControl(swings, 1, thinker:GetAbsOrigin() + Vector(0, 0, 300))
    ParticleManager:SetParticleControl(swings, 2, thinker:GetAbsOrigin() + Vector(0, 0, 1000))
    ParticleManager:SetParticleControl(swings, 3, Vector(3, 0, 0))
    self:AddParticle(swings, true, false, -1, false, false)

    local particle = ParticleManager:CreateParticle("particles/underlords/enno/enno_all_out_attack_character.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    self:AddParticle(particle, false, false, -1, false, false)

    local particle_debuf = ParticleManager:CreateParticle("particles/hoodwink_swing_debuff2hoodwink_swing_debuff.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl( particle_debuf, 15, thinker:GetAbsOrigin() + Vector(0, 0, 500) )
    self:AddParticle(particle_debuf, false, false, -1, false, false)

    self:GetParent():EmitSound("Underlord_Enno.AllOutAttack_Rope")

    self:StartIntervalThink(0.01)
end
function modifier_enno_attack_debuff:CheckState()
    return
    {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_FLYING] = true,
    }
end
function modifier_enno_attack_debuff:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
    }
end

function modifier_enno_attack_debuff:GetOverrideAnimation()
    return ACT_DOTA_FLAIL
end

function modifier_enno_attack_debuff:GetModifierIncomingDamage_Percentage()
    return self.bonus_damage
end