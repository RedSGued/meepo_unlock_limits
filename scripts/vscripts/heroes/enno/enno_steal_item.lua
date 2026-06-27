LinkLuaModifier("modifier_enno_steal_item_steal_time", "heroes/enno/enno_steal_item", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_enno_steal_item", "heroes/enno/enno_steal_item", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_enno_steal_item_passive_talent", "heroes/enno/enno_steal_item", LUA_MODIFIER_MOTION_NONE)

enno_steal_item = class({})

function enno_steal_item:Precache(context)
    PrecacheResource( "particle", 'particles/ultimate/ultimate.vpcf', context )
end

enno_steal_item.exceiptions =
{
    ["item_ward_observer"] = true,
    ["item_ward_sentry"] = true,
    ["item_ward_dispenser"] = true,
    ["item_infused_raindrop"] = true,
    ["item_tpscroll"] = true,
    ["item_smoke_of_deceit"] = true,
    ["item_clarity"] = true,
    ["item_enchanted_mango"] = true,
    ["item_flask"] = true,
    ["item_dust"] = true,
    ["item_famango"] = true,
    ["item_great_famango"] = true,
    ["item_greater_famango"] = true,
    ["item_tango"] = true,
    ["item_blood_grenade"] = true,
    --["item_rapier"] = true,
}

function enno_steal_item:GetIntrinsicModifierName()
    return "modifier_enno_steal_item_passive_talent"
end

function enno_steal_item:OnAbilityPhaseStart()
    if not IsServer() then return end
    self:GetCaster():SetBodygroupByName("test", 1)
end

function enno_steal_item:OnAbilityPhaseInterrupted()
    if not IsServer() then return end
    self:GetCaster():SetBodygroupByName("test", 0)
end

function enno_steal_item:OnSpellStart()
    if not IsServer() then return end
    local target = self:GetCursorTarget()
    local items = self:GetItemList(target)
    if #items == 0 then
        self:RefundManaCost()
        self:EndCooldown()
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID()), "CreateIngameErrorMessage", {message="У противника нечего красть!"})
        return
    end
    if self:GetCaster():GetNumItemsInInventory() >= 9 then
        self:RefundManaCost()
        self:EndCooldown()
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID()), "CreateIngameErrorMessage", {message="Нет места для предмета!"})
        return
    end
    self:GetCaster():EmitSound("Underlord_Enno.EscapeArtist_Cast")

    local dir = target:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()
    dir.z = 0
    local speed = dir:Length2D() * 2
    local distance = dir:Length2D()
    dir = dir:Normalized()

    local hook_particle = ParticleManager:CreateParticle( "particles/ultimate/ultimate.vpcf", PATTACH_CUSTOMORIGIN, nil )
    ParticleManager:SetParticleAlwaysSimulate( hook_particle )
    ParticleManager:SetParticleControlEnt( hook_particle, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_weapon", self:GetCaster():GetOrigin(), true )
    ParticleManager:SetParticleControlEnt( hook_particle, 1, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetOrigin(), true )
    ParticleManager:SetParticleControl( hook_particle, 2, Vector( speed, distance, 100 ) )
    ParticleManager:SetParticleControl( hook_particle, 3, Vector(1,0,0) )
    ParticleManager:SetParticleControl( hook_particle, 4, Vector( 4, 0, 0 ) )
    ParticleManager:SetParticleControl( hook_particle, 5, Vector( 0, 0, 0 ) )
    ParticleManager:SetParticleControlEnt( hook_particle, 7, self:GetCaster(), PATTACH_CUSTOMORIGIN, nil, self:GetCaster():GetOrigin(), true )

    local modifier_enno_steal_item_steal_time = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_enno_steal_item_steal_time", {target = target:entindex()})
    local item_count = self:GetSpecialValueFor("item_count")
    if modifier_enno_steal_item_steal_time then
        if item_count == 1 then
            local mass_reach = items[RandomInt(1, #items)]
            table.sort(items, function(x,y) return x.gold > y.gold end )
            if #items > 2 then
                mass_reach = items[RandomInt(1, 2)]
            end
            modifier_enno_steal_item_steal_time.item = mass_reach.name
            Timers:CreateTimer(distance / (speed * 4), function()
                target:EmitSound("Underlord_Enno.EscapeArtist_Return_Impact")
            end)
            Timers:CreateTimer(distance / speed, function()
                ParticleManager:SetParticleControl( hook_particle, 2, Vector( speed * 2, distance, 100 ) )
                ParticleManager:SetParticleControlEnt( hook_particle, 1, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_weapon", self:GetCaster():GetOrigin(), true )
                Timers:CreateTimer(distance / speed, function()
                    if hook_particle then
                        ParticleManager:DestroyParticle(hook_particle, true)
                    end
                    modifier_enno_steal_item_steal_time:Destroy()
                end)
            end)
        end
    end
    self:GetCaster():SetBodygroupByName("test", 0)
end

function enno_steal_item:GetItemList(target)
    if not IsServer() then return end
    local items = {}
    for i = 0, 5 do
        local item = target:GetItemInSlot(i)
        if item and self.exceiptions[item:GetAbilityName()] == nil then
            local item_info = {}
            item_info["name"] = item:GetAbilityName()
            item_info["gold"] = item:GetCost()
            table.insert(items, item_info)
        end
    end
    return items
end

modifier_enno_steal_item_steal_time = class({})
function modifier_enno_steal_item_steal_time:IsPurgable() return false end
function modifier_enno_steal_item_steal_time:IsPurgeException() return false end
function modifier_enno_steal_item_steal_time:IsHidden() return true end

function modifier_enno_steal_item_steal_time:OnCreated(params)
    if not IsServer() then return end
    self.target = EntIndexToHScript(params.target)
    self.item = nil
    self:GetAbility():SetActivated(false)
    self:GetAbility():EndCooldown()
    --local items = self:GetAbility():GetItemList(self.target)
    --local steal_items = {}
    --local item_count = self:GetAbility():GetSpecialValueFor("item_count")
    --for i=1,item_count do
    --    if #items > 0 then
    --        table.insert(steal_items, table.remove(items, RandomInt(1, #items)))
    --    end
    --end
    --CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID()), "enno_get_steal_items", {items = steal_items})
end

function modifier_enno_steal_item_steal_time:OnDestroy()
    if not IsServer() then return end
    CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID()), "enno_close_steal_items", {})
    if self.item == nil then
        self:GetAbility():SetActivated(true)
        return 
    end
    if self:GetCaster():GetNumItemsInInventory() >= 9 then
        self:GetAbility():SetActivated(true)
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID()), "CreateIngameErrorMessage", {message="Нет места для предмета!"})
        return
    end
    if not self:GetParent():IsAlive() then 
        self:GetAbility():SetActivated(true)
        return 
    end
    self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_enno_steal_item", {duration = self:GetAbility():GetSpecialValueFor("duration"), item = self.item, target = self.target:entindex()})
    self:GetAbility():SetActivated(true)
end

modifier_enno_steal_item = class({})
function modifier_enno_steal_item:IsPurgable() return false end
function modifier_enno_steal_item:IsPurgeException() return false end
--function modifier_enno_steal_item:RemoveOnDeath() return false end

function modifier_enno_steal_item:OnCreated(params)
    if not IsServer() then return end
    self.item_target_name = params.item
    self.target = EntIndexToHScript(params.target)
    local enno_steal_item_cancel = self:GetCaster():FindAbilityByName("enno_steal_item_cancel")
    if enno_steal_item_cancel then
        enno_steal_item_cancel:SetLevel(1)
    end
    self:GetCaster():SwapAbilities("enno_steal_item", "enno_steal_item_cancel", false, true)
    self.item = self:GetCaster():AddItemByName(self.item_target_name)
    if self.item and not self.item:IsNull() then
        self.item:SetDroppable(false)
        self.item:SetSellable(false)
        self.item:SetCombineLocked(true)
        self.item:SetPurchaseTime(0)
    end

    self.item_target = self.target:FindItemInInventory(self.item_target_name)
    if self.item_target then
        self.item_target:Destroy()
    end
    self.item_target_fake = self.target:AddItemByName("item_enno_fake")
    if self.item_target_fake and not self.item_target_fake:IsNull() then
        self.item_target_fake:SetDroppable(false)
        self.item_target_fake:SetSellable(false)
        self.item_target_fake:SetCombineLocked(true)
        self.item_target_fake:SetPurchaseTime(0)
    end
    self:StartIntervalThink(FrameTime())
end

function modifier_enno_steal_item:OnIntervalThink()
    if not IsServer() then return end
    if self.item and not self.item:IsNull() then
        self.item:SetCombineLocked(true)
        self.item:SetPurchaseTime(0)
        self.item.fake = true
    end
    if self.item_target_fake and not self.item_target_fake:IsNull() then
        self.item_target_fake:SetCombineLocked(true)
        self.item_target_fake:SetPurchaseTime(0)
        self.item_target_fake.fake = true
    end
end

function modifier_enno_steal_item:OnDestroy()
    if not IsServer() then return end
    self:GetCaster():SwapAbilities("enno_steal_item_cancel", "enno_steal_item", false, true)
    if self.item and not self.item:IsNull() then
        local container = self.item:GetContainer()
        if container then
            UTIL_Remove(container)
        end
        self.item:Destroy()
    end
    if self.item_target_fake and not self.item_target_fake:IsNull() then
        self.item_target_fake:Destroy()
    end
    local return_item = self.target:AddItemByName(self.item_target_name)
    local enno_steal_item = self:GetCaster():FindAbilityByName("enno_steal_item")
    if enno_steal_item then
        enno_steal_item:SetActivated(true)
        enno_steal_item:UseResources(false, false, false, true)
    end
end

enno_steal_item_cancel = class({})

function enno_steal_item_cancel:OnSpellStart()
    if not IsServer() then return end
    local modifier_enno_steal_item = self:GetCaster():FindModifierByName("modifier_enno_steal_item")
    if modifier_enno_steal_item then
        modifier_enno_steal_item:Destroy()
    end
end

modifier_enno_steal_item_passive_talent = class({})

function modifier_enno_steal_item_passive_talent:IsHidden() return true end
function modifier_enno_steal_item_passive_talent:IsPurgable() return false end
function modifier_enno_steal_item_passive_talent:IsPurgeException() return false end
function modifier_enno_steal_item_passive_talent:RemoveOnDeath() return false end
function modifier_enno_steal_item_passive_talent:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE
    }
end
function modifier_enno_steal_item_passive_talent:GetModifierPercentageCooldown(params)
    local cooldown_bonus = self:GetAbility():GetSpecialValueFor("cooldown_bonus")
    if cooldown_bonus > 0 then
        if params.ability and params.ability:IsItem() and params.ability.fake then
            return cooldown_bonus
        end
    end
end