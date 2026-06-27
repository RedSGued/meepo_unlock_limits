modifier_silencer_disable_chat = modifier_silencer_disable_chat or class({})
function modifier_silencer_disable_chat:IsPurgable() return false end
function modifier_silencer_disable_chat:IsPurgeException() return false end
function modifier_silencer_disable_chat:RemoveOnDeath() return false end
function modifier_silencer_disable_chat:IsHidden() return true end

function modifier_silencer_disable_chat:OnCreated(data)
    -- self:StartIntervalThink(FrameTime())
    -- self.default_voice_volume = Convars:GetFloat("snd_voipvolume")
    -- self.default_private = Convars:GetInt("dota_chat_filter_settings")
    if not IsServer() then
        return 
    end
    ListenToGameEvent("player_chat", Dynamic_Wrap( self, "OnChat" ), self )
end

function modifier_silencer_disable_chat:OnIntervalThink()
    if IsClient() then
        if self:GetStackCount() == 1 then
            -- SendToConsole("snd_voipvolume 0.01")
            -- SendToConsole("dota_chat_filter_settings 0")
        else
            -- SendToConsole("snd_voipvolume " .. self.default_voice_volume)
            -- SendToConsole("dota_chat_filter_settings " .. self.default_private)
        end
    end
    if IsServer() then
        if self:GetCaster():IsAlive() then
            self:SetStackCount(1)
        else
            self:SetStackCount(0)
        end 
    end
end

function modifier_silencer_disable_chat:OnDestroy()
    if not IsClient() then return end
    -- SendToConsole("snd_voipvolume " .. self.default_voice_volume)
    -- SendToConsole("dota_chat_filter_settings " .. self.default_private)
end

function modifier_silencer_disable_chat:OnChat(data)
    local hero = PlayerResource:GetSelectedHeroEntity(data.playerid)
    if hero and hero ~= self:GetParent() then
        if self:containsProfanity(data.text) then
            EmitSoundOn("Hero_Silencer.LastWord.Damage", hero)
            hero:Kill(self:GetAbility(), self:GetParent())
            return
        end
        EmitSoundOn("Hero_Silencer.LastWord.Damage", hero)
        ApplyDamage({
            victim = hero,
            attacker = self:GetCaster(),
            damage = data.text:len() * 0.02 * hero:GetMaxHealth(),
            damage_type = DAMAGE_TYPE_PURE,
            damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_NO_DAMAGE_MULTIPLIERS,
            ability = self:GetAbility()
        })
    end
end

function modifier_silencer_disable_chat:containsProfanity(text)
    -- Приводим текст к нижнему регистру для унификации проверки
    local lowerText = string.lower(text)
    
    -- Расширенный список паттернов для русской нецензурной лексики (включая обходные варианты)
    local russianPatterns = {
        -- Основные матерные слова
        "[^а-я]ху[яйеёий][^а-я]", "[^а-я]п[иі1!]зд[^а-я]", "[^а-я]еб[ауеёий][^а-я]",
        "[^а-я]бля[тдц][^а-я]", "[^а-я]муд[ао][кцш][^а-я]", "[^а-я]г[ао]ндон[^а-я]",
        "[^а-я]д[ао]лб[ао][^а-я]", "[^а-я]за[её]б[^а-я]", "[^а-я]м[ао]нд[ао][^а-я]",
        "[^а-я]сучк[^а-я]", "[^а-я]шлюх[^а-я]", "[^а-я]дроч[^а-я]",
        "[^а-я]педик[^а-я]", "[^а-я]пид[аоо]р[^а-я]", "[^а-я]сос[иі][^а-я]",
        
        -- Вариации с заменой букв
        "х[уy][яйеёий]", "п[иі1!][з3]д", "ъ[её]б", "б[л6][яa][тдц]",
        "м[уy]д[аa][кkк]", "г[аa]н[дd][оo0]н", "д[аa]л[б6][аa]",
        
        -- Оскорбительные сокращения
        "[^а-я]хер[^а-я]", "[^а-я]хр[её]н[^а-я]", "[^а-я]дер[ьъ]м[^а-я]"
    }

    
    -- Проверка русских паттернов
    for _, pattern in ipairs(russianPatterns) do
        if string.find(lowerText, pattern) then
            return true
        end
    end
    
    -- Проверка на попытки обхода через повторения (например: "хууууй")
if string.find(lowerText, "([хуепбмгдсш])(%1%1+)[^а-я]") then
    return true
end
    
    -- Проверка на разделение слова символами (например: "х.у.й")
    if string.find(lowerText, "х[%.%*%-%_]?у[%.%*%-%_]?[яй]") then
        return true
    end
    
    return false
end