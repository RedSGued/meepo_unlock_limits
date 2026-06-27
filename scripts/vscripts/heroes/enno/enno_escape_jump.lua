LinkLuaModifier("modifier_enno_escape_jump", "heroes/enno/enno_escape_jump", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_enno_escape_jump_anim", "heroes/enno/enno_escape_jump", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_arc_lua", "modifiers/modifier_generic_arc_lua", LUA_MODIFIER_MOTION_BOTH)
LinkLuaModifier("modifier_generic_knockback_lua", "modifiers/modifier_generic_arc_lua", LUA_MODIFIER_MOTION_BOTH)

enno_escape_jump = class({})

function enno_escape_jump:Precache(context)
    PrecacheResource( "particle", 'particles/enno/second_spell/second_spell.vpcf', context )
    PrecacheResource( "particle", 'particles/units/heroes/hero_snapfire/hero_snapfire_ultimate_calldown.vpcf', context )
    PrecacheResource( "particle", 'particles/neutral_fx/ogre_bruiser_smash.vpcf', context )
end

function enno_escape_jump:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function enno_escape_jump:OnAbilityPhaseStart()
    if not IsServer() then return end
    self:GetCaster():SetBodygroupByName("test", 1)
    self:GetCaster():AddNewModifier( self:GetCaster(), self, "modifier_enno_escape_jump_anim", {duration = self:GetSpecialValueFor("channel_time")})
end

function enno_escape_jump:OnAbilityPhaseInterrupted()
    if not IsServer() then return end
    self:GetCaster():SetBodygroupByName("test", 0)
    local modifier_enno_escape_jump_anim = self:GetCaster():FindModifierByName("modifier_enno_escape_jump_anim")
    if modifier_enno_escape_jump_anim then
        modifier_enno_escape_jump_anim.fail = true
        modifier_enno_escape_jump_anim:Destroy()
    end
end

modifier_enno_escape_jump_anim = class({})
function modifier_enno_escape_jump_anim:IsPurgable() return false end
function modifier_enno_escape_jump_anim:IsPurgeException() return false end
function modifier_enno_escape_jump_anim:IsHidden() return true end
function modifier_enno_escape_jump_anim:OnCreated(params)
    if not IsServer() then return end
    self.point = self:GetCaster():GetAbsOrigin()
    self:GetCaster():SetBodygroupByName("test", 1)
end
function modifier_enno_escape_jump_anim:OnDestroy()
    if not IsServer() then return end
    if self.fail ~= nil then return end
    self:GetCaster():Purge(false, true, false, false, false)
    self:GetCaster():SetBodygroupByName("test", 0)

    local next_point = self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector() * 800
    next_point.z = 2500

    local particle_vantuz = ParticleManager:CreateParticle("particles/enno/second_spell/second_spell.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(particle_vantuz, 1, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_weapon", self:GetCaster():GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(particle_vantuz, 2, next_point)
    ParticleManager:ReleaseParticleIndex(particle_vantuz)
    self:GetCaster():EmitSound("Underlord_Enno.EscapeArtist_Cast")
    self:GetCaster():AddNewModifier( self:GetCaster(), self:GetAbility(), "modifier_enno_escape_jump", {duration = 5.5, x = self.point.x, y = self.point.y})
end

function modifier_enno_escape_jump_anim:CheckState()
    return
    {
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_CANNOT_TARGET_ENEMIES] = true,
    }
end

modifier_enno_escape_jump = class({})
function modifier_enno_escape_jump:IsHidden() return false end
function modifier_enno_escape_jump:IsDebuff() return false end
function modifier_enno_escape_jump:IsPurgable() return false end

function modifier_enno_escape_jump:OnCreated( kv )
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	self.radius = self:GetAbility():GetSpecialValueFor( "radius" )
	self.damage = self:GetAbility():GetSpecialValueFor( "damage" )
	self.duration = self:GetAbility():GetSpecialValueFor( "stun_duration" )
	if not IsServer() then return end
    MeepoBossMode:AddedOrdersModifier(self)
    local enno_rotate_of_death = self:GetCaster():FindAbilityByName("enno_rotate_of_death")
    if enno_rotate_of_death then
        enno_rotate_of_death:SetActivated(false)
    end
    local enno_attack_passive = self:GetCaster():FindAbilityByName("enno_attack_passive")
    if enno_attack_passive then
        enno_attack_passive:SetActivated(false)
    end
    local enno_steal_item = self:GetCaster():FindAbilityByName("enno_steal_item")
    if enno_steal_item then
        enno_steal_item:SetActivated(false)
    end
    local enno_steal_item_cancel = self:GetCaster():FindAbilityByName("enno_steal_item_cancel")
    if enno_steal_item_cancel then
        enno_steal_item_cancel:SetActivated(false)
    end
    self:GetAbility():EndCooldown()
    self:GetAbility():SetActivated(false)
    local enno_escape_jump_cancel = self:GetCaster():FindAbilityByName("enno_escape_jump_cancel")
    if enno_escape_jump_cancel then
        enno_escape_jump_cancel:SetLevel(1)
    end
	self.abilityDamageType = self:GetAbility():GetAbilityDamageType()
	local arc_height = 2000
	self.point = Vector( kv.x, kv.y, 0 )
	self.interrupted = false
    self.order_active = true
    self.particle = nil
    self.abs = self:GetParent():GetAbsOrigin()
    self.timecost = (kv.duration/2) + 2
    self.current_point = self:GetParent():GetAbsOrigin()
    self.choose_point = self:GetParent():GetAbsOrigin()

    local parent = self:GetParent()
    Timers:CreateTimer(0.5, function()
        self.particle = ParticleManager:CreateParticleForTeam("particles/units/heroes/hero_snapfire/hero_snapfire_ultimate_calldown.vpcf", PATTACH_WORLDORIGIN, self:GetCaster(), self:GetCaster():GetTeamNumber())
        ParticleManager:SetParticleControl( self.particle, 0, self.current_point )
        ParticleManager:SetParticleControl( self.particle, 1, Vector( self.radius, 0, -self.radius*(self:GetDuration()/self:GetRemainingTime()) ) )
        ParticleManager:SetParticleControl( self.particle, 2, Vector( 0, 0, 0 ) )
        self:AddParticle(self.particle, false, false, -1, false, false)
        parent:AddNoDraw()
        self:GetCaster():SwapAbilities("enno_escape_jump", "enno_escape_jump_cancel", false, true)
    end)
    
	self:StartIntervalThink( 0.01 )
end

function modifier_enno_escape_jump:OnOrder( params )
    if params.unit~=self:GetParent() then return end
    if  params.order_type==DOTA_UNIT_ORDER_MOVE_TO_POSITION then
        self:SetValidTarget( params.new_pos )
    elseif 
        params.order_type==DOTA_UNIT_ORDER_MOVE_TO_TARGET or
        params.order_type==DOTA_UNIT_ORDER_ATTACK_TARGET
    then
        self:SetValidTarget( params.target:GetOrigin() )
    end
end

function modifier_enno_escape_jump:CheckState()
    return
    {
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_MUTED] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_CANNOT_TARGET_ENEMIES] = true,
        [MODIFIER_STATE_ROOTED] = true
    }
end

function modifier_enno_escape_jump:SetValidTarget(point)
    if not IsServer() then return end
    if not self.order_active then return end
    self.choose_point = point
end

function modifier_enno_escape_jump:OnDestroy()
	if not IsServer() then return end
    local enno_rotate_of_death = self:GetCaster():FindAbilityByName("enno_rotate_of_death")
    if enno_rotate_of_death then
        enno_rotate_of_death:SetActivated(true)
    end
    local enno_attack_passive = self:GetCaster():FindAbilityByName("enno_attack_passive")
    if enno_attack_passive then
        enno_attack_passive:SetActivated(true)
    end
    local enno_steal_item = self:GetCaster():FindAbilityByName("enno_steal_item")
    if enno_steal_item then
        enno_steal_item:SetActivated(true)
    end
    local enno_steal_item_cancel = self:GetCaster():FindAbilityByName("enno_steal_item_cancel")
    if enno_steal_item_cancel then
        enno_steal_item_cancel:SetActivated(true)
    end
    self:GetAbility():SetActivated(true)
    self:GetAbility():UseResources(false, false,false,true)
    self:GetCaster():SwapAbilities("enno_escape_jump_cancel", "enno_escape_jump", false, true)
	if self.interrupted then return end
	local enemies = FindUnitsInRadius( self.parent:GetTeamNumber(), self.current_point, nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
	local damageTable = { attacker = self.parent, damage = self.damage, damage_type = self.abilityDamageType, ability = self.ability }
	for _,enemy in pairs(enemies) do
		damageTable.victim = enemy
		ApplyDamage( damageTable )
		enemy:AddNewModifier( self.parent, self.ability, "modifier_stunned", { duration = self.duration * (1-enemy:GetStatusResistance()) })
	end
    local enno_escape_jump_cancel = self:GetCaster():FindAbilityByName("enno_escape_jump_cancel")
    if enno_escape_jump_cancel then
        enno_escape_jump_cancel:SetActivated(true)
    end
    local particle = ParticleManager:CreateParticle("particles/ogre_hit_spin.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl( particle, 0, self:GetParent():GetAbsOrigin() )
    ParticleManager:ReleaseParticleIndex(particle)
    GridNav:DestroyTreesAroundPoint( self.current_point, self.radius/2, false )
    --FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
end

function modifier_enno_escape_jump:OnIntervalThink()
    local range = self:GetAbility():GetSpecialValueFor("range")
    local dir = (self.choose_point - self.current_point):Normalized()
    local length = (self.abs - (self.current_point + dir * (600 * 0.01))):Length2D()
    local length_next = (self.choose_point - self.current_point):Length2D()
    if length <= range then
        self.current_point = self.current_point + dir * (600 * 0.01)
        if length_next >= 10 then
            if self.particle then
                ParticleManager:SetParticleControl( self.particle, 0, self.current_point )
            end
        end
    end
    self.timecost = self.timecost - 0.01
    if self.timecost <= 0 then
	    self.current_point.z = self.parent:GetOrigin().z
	    self.parent:SetOrigin( self.current_point )
        self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_2_END)
        self.order_active = false
        self:StartIntervalThink(-1)
        local enno_escape_jump_cancel = self:GetCaster():FindAbilityByName("enno_escape_jump_cancel")
        if enno_escape_jump_cancel then
            enno_escape_jump_cancel:SetActivated(false)
        end

        self:GetCaster():SetAbsOrigin(self:GetCaster():GetAbsOrigin() + Vector(0,0,800))
        local arc = self:GetCaster():AddNewModifier(
            self:GetCaster(),
            self,
            "modifier_generic_arc_lua",
            {
                target_x = self:GetCaster():GetAbsOrigin().x,
                target_y = self:GetCaster():GetAbsOrigin().y,
                duration = 0.4,
                height = 50,
                fix_end = false,
                isStun = true,
                end_offset = 0,
                start_offset = 800,
            }
        )
        Timers:CreateTimer(FrameTime(), function()
            self:GetParent():EmitSound("Underlord_Enno.EscapeArtist_Travel")
            self:GetParent():RemoveNoDraw()
        end)
    end
end

enno_escape_jump_cancel = class({})

function enno_escape_jump_cancel:OnSpellStart()
    if not IsServer() then return end
    local modifier_generic_arc_lua = self:GetCaster():FindModifierByName("modifier_generic_arc_lua")
    if modifier_generic_arc_lua then
        modifier_generic_arc_lua:Destroy()
    end
    local modifier_enno_escape_jump = self:GetCaster():FindModifierByName("modifier_enno_escape_jump")
    if modifier_enno_escape_jump then
        modifier_enno_escape_jump.timecost = 0
        modifier_enno_escape_jump.order_active = false
        modifier_enno_escape_jump:SetDuration(0.5, true)
    end
    local enno_escape_jump_cancel = self:GetCaster():FindAbilityByName("enno_escape_jump_cancel")
    if enno_escape_jump_cancel then
        enno_escape_jump_cancel:SetActivated(false)
    end
end