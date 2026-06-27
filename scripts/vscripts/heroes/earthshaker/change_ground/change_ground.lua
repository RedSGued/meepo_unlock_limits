LinkLuaModifier("modifier_change_ground_cast", "heroes/earthshaker/change_ground/modifier_change_ground_cast", LUA_MODIFIER_MOTION_VERTICAL)
LinkLuaModifier("modifier_change_ground_jump", "heroes/earthshaker/change_ground/modifier_change_ground_jump", LUA_MODIFIER_MOTION_BOTH)
LinkLuaModifier("modifier_change_ground_walk", "heroes/earthshaker/change_ground/modifier_change_ground_walk", LUA_MODIFIER_MOTION_BOTH)

change_ground = change_ground or class({})

function change_ground:Precache(ctx)
    PrecacheResource("Particle", "amir4an/particles/earthshaker_god/amir4an_earthshaker_god_pre_cast_ult.vpcf", ctx)
    PrecacheResource("Particle", "particles/econ/items/earthshaker/earthshaker_arcana/earthshaker_arcana_echoslam_start_v2.vpcf", ctx)
    PrecacheResource("Particle", "particles/econ/items/earthshaker/earthshaker_arcana/earthshaker_arcana_echoslam_ground_v2.vpcf", ctx)
    PrecacheResource("Particle", "particles/econ/items/earthshaker/earthshaker_arcana/earthshaker_arcana_echoslam_proj_v2.vpcf", ctx)
    PrecacheResource("Particle", "particles/earthshaker_change_ground_wave/earthshaker_change_ground_wave_proj.vpcf", ctx)
end

function change_ground:OnAbilityPhaseStart()
    local caster = self:GetCaster()
    local rate = 1 / self:GetCastPointModifier()
    caster:StartGesture(ACT_DOTA_FLAIL)
    local duration = self:GetCastPoint() * self:GetCastPointModifier()
    caster:AddNewModifier(caster, self, "modifier_change_ground_cast", {duration=duration})
    caster:EmitSound("Earthshaker.ChangeGround.Cast")
end

function change_ground:OnAbilityPhaseInterrupted()
    local caster = self:GetCaster()
    caster:FadeGesture(ACT_DOTA_FLAIL)
    caster:RemoveModifierByName("modifier_change_ground_cast")
    caster:StopSound("Earthshaker.ChangeGround.Cast")
end

function change_ground:OnSpellStart()
    local caster = self:GetCaster()
    caster:FadeGesture(ACT_DOTA_FLAIL)
    caster:AddNewModifier(caster, self, "modifier_change_ground_jump", {duration=0.5})
    caster:EmitSound("Earthshaker.ChangeGround.Fly")
end

function change_ground:DoEcho()
    local caster = self:GetCaster()
    local counter = 0
    for _, enemy in pairs(self.echo_enemies) do
        local base_damage = self:GetSpecialValueFor("base_damage")
        local damage = self:GetSpecialValueFor("damage")
        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage_type = DAMAGE_TYPE_PURE,
            damage = base_damage,
            ability = self
        })
        local proj_damage = damage
        if enemy:IsRealHero() then
            local particle = ParticleManager:CreateParticle("particles/econ/items/earthshaker/earthshaker_arcana/earthshaker_arcana_echoslam_ground_v2.vpcf", PATTACH_ABSORIGIN_FOLLOW, enemy)
            ParticleManager:SetParticleControlEnt(particle, 1, caster, PATTACH_ABSORIGIN_FOLLOW, nil, Vector(), false)
            ParticleManager:SetParticleControl(particle, 6, Vector(1, 1, 1))
            ParticleManager:SetParticleControl(particle, 10, Vector(3, 0, 0))
            ParticleManager:ReleaseParticleIndex(particle)
            counter = counter + 1
        else
            proj_damage = proj_damage * 0.75
        end
        for _, enemy_target in pairs(self.echo_enemies) do
            if enemy_target ~= enemy then
                ProjectileManager:CreateTrackingProjectile({
                    EffectName = "particles/econ/items/earthshaker/earthshaker_arcana/earthshaker_arcana_echoslam_proj_v2.vpcf",
                    Ability = self,
                    Source = enemy,
                    vSourceLoc = enemy:GetAbsOrigin(),
                    Target = enemy_target,
                    iMoveSpeed = 1200,
                    bDodgeable = false,
                    ExtraData = {
                        damage = proj_damage,
                        type = 0
                    }
                })
            end
        end
    end
    local echo_particle = ParticleManager:CreateParticle("particles/econ/items/earthshaker/earthshaker_arcana/earthshaker_arcana_echoslam_start_v2.vpcf", PATTACH_ABSORIGIN, caster)
    ParticleManager:SetParticleControl(echo_particle, 1, Vector(1, 0, 0))
    ParticleManager:SetParticleControl(echo_particle, 10, Vector(4, 0, 0))
    ParticleManager:SetParticleControl(echo_particle, 11, Vector(counter, counter, 0))
end

function change_ground:FindNext(target)
    print("FindNext", target:GetUnitName())
    local caster = self:GetCaster()
    local enemies = FindUnitsInRadius(caster:GetTeam(), target:GetAbsOrigin(), nil, self:GetSpecialValueFor("find_radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0, 0, false)
    local do_echo_flag = true
    for _, enemy in pairs(enemies) do
        local flag = true
        for _, echo_enemy in pairs(self.echo_enemies) do
            if echo_enemy == enemy then
                flag = false
                break
            end
        end
        if flag then
            table.insert( self.echo_enemies, enemy )
            if enemy:IsRealHero() then
                self.cached_enemies[target] = enemy 
                do_echo_flag = false
                self:FindNext(enemy)
            end
        end
    end
    if do_echo_flag then
        self:DoEcho()
    end
end

function change_ground:OnGroundHit()
    local caster = self:GetCaster()
    self.cached_enemies = {}
    self.echo_enemies = {}
    self:FindNext(caster)
end

function change_ground:OnProjectileHit_ExtraData(hTarget, vLocation, extraData)
    if not hTarget then return end
    if extraData.type == 0 then
        ApplyDamage(
            {
                attacker = self:GetCaster(),
                victim = hTarget,
                ability = self,
                damage = extraData.damage,
                damage_type = DAMAGE_TYPE_PURE,
            }
        )
    end
end