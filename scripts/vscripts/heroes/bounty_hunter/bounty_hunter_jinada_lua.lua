LinkLuaModifier( "modifier_bounty_hunter_jinada_lua_passive", "heroes/bounty_hunter/bounty_hunter_jinada_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_bounty_hunter_jinada_lua_crit", "heroes/bounty_hunter/bounty_hunter_jinada_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_jinada_steal_item", "heroes/bounty_hunter/bounty_hunter_jinada_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_jinada_steal_item_notification", "heroes/bounty_hunter/bounty_hunter_jinada_lua", LUA_MODIFIER_MOTION_NONE )

bounty_hunter_jinada_lua = class({})


bounty_hunter_jinada_lua.items_skip = {
    ["item_gem"] = true,
    ["item_rapier"] = true,
}

function bounty_hunter_jinada_lua:Spawn()
    if not IsServer() then return end
    Timers:CreateTimer(FrameTime(), function()
        if self:GetCaster():IsIllusion() and IsServer() and self:GetAutoCastState() then
            self:ToggleAutoCast()
        end
    end)
end

function bounty_hunter_jinada_lua:Precache(context)
    PrecacheResource( "particle", 'particles/units/heroes/hero_bounty_hunter/bounty_hunter_jinda_slow.vpcf', context )
    PrecacheResource( "particle", 'particles/units/heroes/hero_bounty_hunter/bounty_hunter_jinada.vpcf', context )
    PrecacheResource( "particle", 'particles/items2_fx/medallion_of_courage.vpcf', context )
    PrecacheResource( "particle", 'particles/units/heroes/hero_bounty_hunter/bounty_hunter_hand_l.vpcf', context )
end

function bounty_hunter_jinada_lua:GetIntrinsicModifierName()
    return "modifier_bounty_hunter_jinada_lua_passive"
end

function bounty_hunter_jinada_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then
        return "bounty_hunter_jinada_30lvl"
    end
    return "bounty_hunter_jinada"
end

function bounty_hunter_jinada_lua:OnUpgrade()
    if not IsServer() then return end
    if self and self:GetLevel() == 1 then
        self:ToggleAutoCast()
    end
end

function bounty_hunter_jinada_lua:IsFreeSlot()
    for i=0, 8 do
        local item = self:GetCaster():GetItemInSlot(i)
        if not item then return true end
    end
    return false
end

function bounty_hunter_jinada_lua:StealRandomItem(target)
    if not self:IsFreeSlot() then return end
    if self:GetCaster():HasModifier("modifier_jinada_steal_item_notification") then return end
    local steal_item = nil
    local items = {}
    for i=0, 8 do
        local item = target:GetItemInSlot(i)
        if not item then goto continue end
        if item:IsStackable() or not item:IsPermanent() then goto continue end
        if self.items_skip[item:GetName()] then goto continue end
        table.insert( items, item )
        ::continue::
    end
    steal_item = items[RandomInt(1, #items)]
    if steal_item then
        local item_name = steal_item:GetName()
        local item_slot = steal_item:GetItemSlot()
        CreateModifierThinker(self:GetCaster(), self, "modifier_jinada_steal_item", {duration=self:GetSpecialValueFor("item_steal_duration"), item_slot = item_slot, ent_index=target:GetEntityIndex()}, Vector(0, 0, 0), DOTA_TEAM_NEUTRALS, false)
        target:AddNewModifier(self:GetCaster(), self, "modifier_jinada_steal_item_notification", {duration=self:GetSpecialValueFor("item_steal_duration"), item_name = item_name})
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_jinada_steal_item_notification", {duration=self:GetSpecialValueFor("item_steal_duration"), item_name = item_name})
    end
end

function bounty_hunter_jinada_lua:OnOrbImpact( params, shuriken )
    self:GetCaster():EmitSound("Hero_BountyHunter.Jinada")

    local particle_hit_fx = ParticleManager:CreateParticle("particles/units/heroes/hero_bounty_hunter/bounty_hunter_jinda_slow.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
    ParticleManager:SetParticleControl(particle_hit_fx, 0, params.target:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(particle_hit_fx)

    local gold_steal = self:GetSpecialValueFor("gold_steal")
    if params.target:IsRealHero() then
        params.target:ModifyGoldFiltered(-gold_steal, false, 0)
        self:GetCaster():ModifyGoldFiltered(gold_steal, false, 0)
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, self:GetCaster(), gold_steal, nil)
    end
    if self:GetCaster().jinada_shuriken == nil or self:GetCaster().jinada_shuriken == false then
        if self:bIsUpgraded() and params.target:IsRealHero() then
            self:StealRandomItem(params.target)
        end
        self:UseResources(false, false, false, true)
    end
end

modifier_bounty_hunter_jinada_lua_passive = class({})

function modifier_bounty_hunter_jinada_lua_passive:IsHidden()
    return true
end

function modifier_bounty_hunter_jinada_lua_passive:IsDebuff()
    return false
end

function modifier_bounty_hunter_jinada_lua_passive:IsPurgable()
    return false
end

function modifier_bounty_hunter_jinada_lua_passive:GetAttributes()
    return MODIFIER_ATTRIBUTE_PERMANENT
end

function modifier_bounty_hunter_jinada_lua_passive:OnCreated( kv )
    self.ability = self:GetAbility()
    self.cast = false
    self.records = {}
    if not IsServer() then return end
    MeepoBossMode:AddedOrdersModifier(self)
    self:StartIntervalThink(FrameTime())
end

function modifier_bounty_hunter_jinada_lua_passive:OnIntervalThink()
    if not IsServer() then return end
    if self:GetAbility():IsFullyCastable() then
        if not self:GetCaster():HasModifier("modifier_bounty_hunter_jinada_lua_crit") then
            self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_bounty_hunter_jinada_lua_crit", {})
        end
    else
        self:GetParent():RemoveModifierByName("modifier_bounty_hunter_jinada_lua_crit")
    end
end

function modifier_bounty_hunter_jinada_lua_passive:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_EVENT_ON_ATTACK,
        MODIFIER_EVENT_ON_ATTACK_FAIL,
        MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
        MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
        MODIFIER_PROPERTY_PROJECTILE_NAME,
        MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL,
    }
    return funcs
end

function modifier_bounty_hunter_jinada_lua_passive:CustomOnAttack( params )
    if params.attacker~=self:GetParent() then return end
    if self:GetParent().jinada_shuriken then
        self.records[params.record] = true
        if self.ability.OnOrbFire then self.ability:OnOrbFire( params ) end
    end
    if self:ShouldLaunch( params.target ) then
        self.records[params.record] = true
        if self.ability.OnOrbFire then self.ability:OnOrbFire( params ) end
    end

    self.cast = false
end

function modifier_bounty_hunter_jinada_lua_passive:GetModifierProcAttack_Feedback( params )
    if self.records[params.record] then
        if self.ability.OnOrbImpact then self.ability:OnOrbImpact( params ) end
    end
end
function modifier_bounty_hunter_jinada_lua_passive:OnAttackFail( params )
    if self.records[params.record] then
        if self.ability.OnOrbFail then self.ability:OnOrbFail( params ) end
    end
end
function modifier_bounty_hunter_jinada_lua_passive:OnAttackRecordDestroy( params )
    self.records[params.record] = nil
end

function modifier_bounty_hunter_jinada_lua_passive:OnOrder( params )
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

function modifier_bounty_hunter_jinada_lua_passive:ShouldLaunch( target )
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

function modifier_bounty_hunter_jinada_lua_passive:FlagExist(a,b)
    local p,c,d=1,0,b
    while a>0 and b>0 do
        local ra,rb=a%2,b%2
        if ra+rb>1 then c=c+p end
        a,b,p=(a-ra)/2,(b-rb)/2,p*2
    end
    return c==d
end

function modifier_bounty_hunter_jinada_lua_passive:GetModifierProcAttack_BonusDamage_Physical(params)
    if self.records[params.record] then
        return self:GetAbility():GetSpecialValueFor("bonus_damage")
    end
end

modifier_bounty_hunter_jinada_lua_crit = class({})

function modifier_bounty_hunter_jinada_lua_crit:IsPurgable() return false end
function modifier_bounty_hunter_jinada_lua_crit:IsHidden() return true end
function modifier_bounty_hunter_jinada_lua_crit:RemoveOnDeath() return false end

function modifier_bounty_hunter_jinada_lua_crit:OnCreated()
    if not IsServer() then return end

    local particle_glow_fx = ParticleManager:CreateParticle("particles/units/heroes/hero_bounty_hunter/bounty_hunter_hand_l.vpcf", PATTACH_ABSORIGIN, self:GetParent())
    ParticleManager:SetParticleControlEnt(particle_glow_fx, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_weapon1", self:GetParent():GetAbsOrigin(), true)
    self:AddParticle(particle_glow_fx, false, false, -1, false, false)

    local particle_glow_fx_2 = ParticleManager:CreateParticle("particles/units/heroes/hero_bounty_hunter/bounty_hunter_hand_l.vpcf", PATTACH_ABSORIGIN, self:GetParent())
    ParticleManager:SetParticleControlEnt(particle_glow_fx_2, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_weapon2", self:GetParent():GetAbsOrigin(), true)
    self:AddParticle(particle_glow_fx_2, false, false, -1, false, false)
end

modifier_jinada_steal_item = modifier_jinada_steal_item or class({})
function modifier_jinada_steal_item:IsPurgable() return false end
function modifier_jinada_steal_item:IsPurgeException() return false end
function modifier_jinada_steal_item:RemoveOnDeath() return false end
function modifier_jinada_steal_item:IsHidden() return false end

function modifier_jinada_steal_item:OnCreated(data)
    if not IsServer() then return end
    self.stealer = self:GetCaster()
    self.target = EntIndexToHScript(data.ent_index)
    local stolen_item = self.target:GetItemInSlot(data.item_slot)
    self.item_name = stolen_item:GetName()
    self.stealer_item = self.stealer:AddItemByName(self.item_name)
    self:BlockItem(self.stealer_item)
    self.stealer_item:SetCurrentCharges(stolen_item:GetCurrentCharges())
    
    self.target:RemoveItem(stolen_item)
    self.plug_item = self.target:AddItemByName("item_bounty_stole_item_lua")
    self:BlockItem(self.plug_item)
    self.plug_item:StartCooldown(self:GetDuration())
end

function modifier_jinada_steal_item:BlockItem(item)
    item:SetDroppable(false)
    item:SetSellable(false)
    item:SetCombineLocked(true)
    item.is_stolen = true
end

function modifier_jinada_steal_item:OnDestroy()
    if not IsServer() then return end
    self.target:RemoveItem(self.plug_item)
    local new_item = self.target:AddItemByName(self.item_name)
    new_item:SetCurrentCharges(self.stealer_item:GetCurrentCharges())


    self.stealer:RemoveItem(self.stealer_item)
end

modifier_jinada_steal_item_notification = modifier_jinada_steal_item_notification or class({})
function modifier_jinada_steal_item_notification:IsPurgable() return false end
function modifier_jinada_steal_item_notification:IsPurgeException() return false end
function modifier_jinada_steal_item_notification:RemoveOnDeath() return false end
function modifier_jinada_steal_item_notification:IsHidden() return false end
function modifier_jinada_steal_item_notification:GetTexture() return self.texture_name end

function modifier_jinada_steal_item_notification:OnCreated(data)
    if not IsServer() then return end
    self:SetHasCustomTransmitterData(true)
    self.item_name = data.item_name
    self.texture_name = GetAbilityTextureNameForAbility(self.item_name)
end

function modifier_jinada_steal_item_notification:AddCustomTransmitterData() 
    return {
	    texture_name = self.texture_name
    } 
end

function modifier_jinada_steal_item_notification:HandleCustomTransmitterData(data)
	self.texture_name = data.texture_name
end