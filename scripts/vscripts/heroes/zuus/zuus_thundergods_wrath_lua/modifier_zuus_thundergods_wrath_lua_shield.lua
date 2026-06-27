modifier_zuus_thundergods_wrath_lua_shield = modifier_zuus_thundergods_wrath_lua_shield or class({})

function modifier_zuus_thundergods_wrath_lua_shield:IsPurgable() return true end
function modifier_zuus_thundergods_wrath_lua_shield:IsPurgeException() return true end
function modifier_zuus_thundergods_wrath_lua_shield:RemoveOnDeath() return true end
function modifier_zuus_thundergods_wrath_lua_shield:IsHidden() return true end

function modifier_zuus_thundergods_wrath_lua_shield:OnCreated(data)
    if not IsServer() then return end
    self.barrier_max = data.damage
    self.barrier_block = data.damage
    self:SetHasCustomTransmitterData( true )
    self:SendBuffRefreshToClients()
end

function modifier_zuus_thundergods_wrath_lua_shield:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_zuus_thundergods_wrath_lua_shield:OnRefresh(data)
    if not IsServer() then return end
    self.barrier_block = self.barrier_block + data.damage
    self.barrier_max = math.max(self.barrier_max, self.barrier_block)
    self:SendBuffRefreshToClients()
end

function modifier_zuus_thundergods_wrath_lua_shield:AddCustomTransmitterData()
    return {
        barrier_max = self.barrier_max,
        barrier_block = self.barrier_block,
    }
end

function modifier_zuus_thundergods_wrath_lua_shield:HandleCustomTransmitterData( data )
    self.barrier_max = data.barrier_max
    self.barrier_block = data.barrier_block
end

function modifier_zuus_thundergods_wrath_lua_shield:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT 
    } 
end

function modifier_zuus_thundergods_wrath_lua_shield:GetModifierIncomingDamageConstant(event)
    local damage = event.damage
    if not IsServer() then
        if event.report_max then
            return self.barrier_max
        else
            return self.barrier_block
        end
    end

    local blocked = math.min( event.damage, self.barrier_block )
    self.barrier_block = self.barrier_block - blocked

    self:SendBuffRefreshToClients()

    return -blocked

end