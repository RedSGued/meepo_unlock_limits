LinkLuaModifier("modifier_teleporting_lua", "items/item_tpscroll_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier( "modifier_bounty_hunter_shuriken_toss_lua_dummy", "heroes/bounty_hunter/bounty_hunter_shuriken_toss_lua", LUA_MODIFIER_MOTION_NONE )

LinkLuaModifier("modifier_item_boots_of_bearing_lua_hidden_unslow", "items/item_boots_of_bearing_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_boots_of_bearing_active_lua", "items/item_boots_of_bearing_lua.lua", LUA_MODIFIER_MOTION_NONE)

item_tpscroll_lua = item_tpscroll_lua or class({})

function item_tpscroll_lua:GetCooldown(iLevel)
    if self:GetCaster():HasItemInInventory("item_travel_boots_lua") or 
	self:GetCaster():HasItemInInventory("item_travel_boots_lua2") or
	self:GetCaster():HasItemInInventory("item_travel_boots_boots_of_bearing_guardian_greaves") then
        return 40
    end
    return self.BaseClass.GetCooldown(self, iLevel)
end

function item_tpscroll_lua:GetChannelTime()
	if self:GetCaster():HasItemInInventory("item_travel_boots_boots_of_bearing_guardian_greaves") then
		return 1.5
	end
    if self:GetCaster():HasItemInInventory("item_travel_boots_lua2") then
        return 2
    end
    return self.BaseClass.GetChannelTime(self)
end

function item_tpscroll_lua:OnSpellStart()
    self.location = self:GetCursorPosition()
	local caster = self:GetCaster()
	local ability = self
	local max_distance = ability:GetSpecialValueFor("maximum_distance")
	local start_pfx_name = "particles/items2_fx/teleport_start.vpcf"
	local end_pfx_name = "particles/items2_fx/teleport_end.vpcf"
    local target_type = DOTA_UNIT_TARGET_BUILDING
	local teleport_units = FindUnitsInRadius(caster:GetTeamNumber(), ability:GetCursorPosition(), nil, 9999999, DOTA_UNIT_TARGET_TEAM_FRIENDLY, target_type, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, FIND_CLOSEST, false)
    if self:GetCaster():HasItemInInventory("item_travel_boots_boots_of_bearing_guardian_greaves") then
		goto continue
	end
    if self:GetCaster():HasItemInInventory("item_travel_boots_lua") then
        target_type = DOTA_UNIT_TARGET_BUILDING + DOTA_UNIT_TARGET_BASIC
    end
    if self:GetCaster():HasItemInInventory("item_travel_boots_lua2") then
        target_type = DOTA_UNIT_TARGET_BUILDING + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO
    end
    self.unit = nil
    for _,teleport_unit in pairs(teleport_units) do
        local class_name = teleport_unit:GetClassname()

        if class_name ~= "npc_dota_lantern" and class_name ~= "npc_dota_mango_tree" and class_name ~= "npc_dota_unit_twin_gate" and teleport_unit ~= caster then
            local teleport_unit_pos = teleport_unit:GetAbsOrigin()
            if class_name == "npc_dota_watch_tower" then
                max_distance = 250
            end
            if teleport_unit:IsCreep() then
                max_distance = 1
            end
            if (self.location - teleport_unit_pos):Length2D() > max_distance then
                self.location = GetGroundPosition((((ability:GetCursorPosition() - teleport_unit_pos):Normalized() * max_distance) + teleport_unit_pos), nil)
            end
            self.unit = teleport_unit
            break
        end
	end
	::continue::
	EmitSoundOn("Portal.Loop_Disappear", caster)
    if not self.unit or self.unit:IsBuilding() then
	    self.unit = CreateUnitByName("npc_dota_companion", self.location, false, nil, nil, caster:GetTeamNumber())
        self.unit:AddNewModifier(self.unit, self, "modifier_bounty_hunter_shuriken_toss_lua_dummy", {})
        self.unit:SetAbsOrigin(self.location)
    end
    EmitSoundOn("Portal.Loop_Appear", self.unit)
	MinimapEvent(caster:GetTeamNumber(), caster, self.location.x, self.location.y, DOTA_MINIMAP_EVENT_TEAMMATE_TELEPORTING, ability:GetChannelTime())
	self.buff = caster:AddNewModifier(caster, ability, "modifier_teleporting_lua", {duration = ability:GetChannelTime()})
	self.start_pfx = ParticleManager:CreateParticle(start_pfx_name, PATTACH_POINT_FOLLOW, caster)
	ParticleManager:SetParticleControl(self.start_pfx, 0, caster:GetAbsOrigin())
	ParticleManager:SetParticleControl(self.start_pfx, 2, Vector(255,255,0))
	ParticleManager:SetParticleControl(self.start_pfx, 3, caster:GetAbsOrigin())
	ParticleManager:SetParticleControl(self.start_pfx, 4, caster:GetAbsOrigin())
	ParticleManager:SetParticleControl(self.start_pfx, 5, Vector(ability:GetChannelTime(),0,0))
	ParticleManager:SetParticleControl(self.start_pfx, 6, caster:GetAbsOrigin())
	self.end_pfx = ParticleManager:CreateParticle(end_pfx_name, PATTACH_POINT, caster)
	ParticleManager:SetParticleControlEnt(self.end_pfx, 0, self.unit, PATTACH_POINT_FOLLOW, "", self.location, true)
	ParticleManager:SetParticleControlEnt(self.end_pfx, 1, self.unit, PATTACH_POINT_FOLLOW, "", self.location, true)
	ParticleManager:SetParticleControlEnt(self.end_pfx, 5, self.unit, PATTACH_POINT_FOLLOW, "", self.location, true)
	ParticleManager:SetParticleControl(self.end_pfx, 4, Vector(1,0,0))
	ParticleManager:SetParticleControlEnt(self.end_pfx, 3, caster, PATTACH_POINT_FOLLOW, "", self.location, true)
	self.buff:AddParticle(self.start_pfx, false, false, 1, false, false)
	self.buff:AddParticle(self.end_pfx, false, false, 1, false, false)
end

function item_tpscroll_lua:OnChannelThink( fInterval )
	AddFOWViewer(self:GetCaster():GetTeamNumber(), self.location, self:GetSpecialValueFor("vision_radius"), FrameTime(), false)
end

function item_tpscroll_lua:OnChannelFinish( bInterrupted )
	local caster = self:GetCaster()
	local ability = self
	if bInterrupted then -- unsuccessful
        self.buff.interrupt = true
		self.buff:Destroy()
	else -- successful
		EmitSoundOnLocationWithCaster(caster:GetAbsOrigin(), "Portal.Hero_Disappear", caster)
        if not self.unit:IsBuilding() then
		    FindClearSpaceForUnit(caster, self.unit:GetAbsOrigin(), true)
        else
		    FindClearSpaceForUnit(caster, self.location, true)
        end
		EmitSoundOnLocationWithCaster(caster:GetAbsOrigin(), "Portal.Hero_Appear", caster)
	end
	if self:GetCaster():HasItemInInventory("item_travel_boots_boots_of_bearing_guardian_greaves") then
		local manaReplenishAmount = self:GetSpecialValueFor("replenish_mana")
		local healAmount = self:GetSpecialValueFor("replenish_health")
		self:GetCaster():Purge(false, true, false, false, false)
	
		local particleCast = ParticleManager:CreateParticle("particles/items3_fx/warmage.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
		ParticleManager:ReleaseParticleIndex(particleCast)
		self:GetCaster():EmitSound("Item.GuardianGreaves.Activate")
		local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetSpecialValueFor("replenish_radius"), DOTA_UNIT_TARGET_TEAM_FRIENDLY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _, hero in pairs(units) do
			print(hero:GetUnitName())
			SendOverheadEventMessage(hero:GetPlayerOwner(), OVERHEAD_ALERT_HEAL, hero, healAmount, self:GetCaster():GetPlayerOwner())
			hero:Heal(healAmount, self)
			if hero:IsHero() then
				local particleHeal = ParticleManager:CreateParticle("particles/items3_fx/warmage_recipient.vpcf", PATTACH_ABSORIGIN_FOLLOW, hero)
				ParticleManager:ReleaseParticleIndex(particleHeal)
			else
				local particleHealNonHero = ParticleManager:CreateParticle("particles/items3_fx/warmage_recipient_nonhero.vpcf", PATTACH_ABSORIGIN_FOLLOW, hero)
				ParticleManager:ReleaseParticleIndex(particleHealNonHero)
			end
	
			SendOverheadEventMessage(hero:GetPlayerOwner(), OVERHEAD_ALERT_MANA_ADD, hero, manaReplenishAmount, self:GetCaster():GetPlayerOwner())
			hero:GiveMana(manaReplenishAmount)
		end
		local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, self:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_FRIENDLY,  DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for k, v in pairs(units) do
			v:AddNewModifier(self:GetCaster(), self, "modifier_item_boots_of_bearing_active_lua", {duration = self:GetSpecialValueFor("duration")})
			v:AddNewModifier(self:GetCaster(), self, "modifier_item_boots_of_bearing_lua_hidden_unslow", {duration = self:GetSpecialValueFor("bonus_ms_duration")})
		end
	end
	StopSoundOn("Portal.Loop_Disappear", caster)
	StopSoundOn("Portal.Loop_Appear", self.unit)
    if self.unit:GetClassname() == "npc_dota_companion" then
	    UTIL_Remove(self.unit)
    end
	MinimapEvent(caster:GetTeamNumber(), caster, self.location.x, self.location.y, DOTA_MINIMAP_EVENT_TEAMMATE_TELEPORTING, -1)

	if self:GetCurrentCharges() == 1 then
		UTIL_Remove(self)
	else
		self:SetCurrentCharges(self:GetCurrentCharges() - 1)
	end
end

modifier_teleporting_lua = modifier_teleporting_lua or class({})

function modifier_teleporting_lua:IsHidden() return false end
function modifier_teleporting_lua:IsPurgable() return false end
function modifier_teleporting_lua:IsDebuff() return false end
function modifier_teleporting_lua:RemoveOnDeath() return true end
function modifier_teleporting_lua:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_teleporting_lua:OnCreated()
	if not IsServer() then return end
	self:GetCaster():StartGesture(ACT_DOTA_TELEPORT)
end

function modifier_teleporting_lua:OnDestroy()
	if not IsServer() then return end
	self:GetCaster():FadeGesture(ACT_DOTA_TELEPORT)
    if not self.interrupt then
	    self:GetCaster():StartGesture(ACT_DOTA_TELEPORT_END)
    end
end