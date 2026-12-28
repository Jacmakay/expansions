-- Jiangshi The Servant of Fear (190019426)
-- DARK / Zombie / Level 3 / 700 ATK / 1000 DEF
-- [REQUIREMENT] You control a Set monster.
-- [EFFECT] Add a Level 4 or lower DARK Spellcaster or Zombie monster from
-- your GY to your hand, then (if a Level 10+ Zombie/Spellcaster is in your GY)
-- destroy 1 opposing Spell/Trap Card.
local s,id=GetID()
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_TOHAND|CATEGORY_DESTROY)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetDescription(aux.Stringid(id,9))
    e1:SetRange(LOCATION_MZONE)
    e1:SetCountLimit(1)
    e1:SetCondition(s.condition)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end
function s.setfilter(c) return c:IsFacedown() and c:IsMonster() end
function s.thfilter(c)
    return c:IsMonster() and c:IsLevelBelow(4) and c:IsAttribute(ATTRIBUTE_DARK)
        and (c:IsRace(RACE_SPELLCASTER) or c:IsRace(RACE_ZOMBIE)) and c:IsAbleToHand()
end
function s.bossfilter(c)
    return c:IsMonster() and c:IsLevelAbove(10)
        and (c:IsRace(RACE_SPELLCASTER) or c:IsRace(RACE_ZOMBIE))
end
function s.stfilter(c) return c:IsOnField() and c:IsSpellTrap() and c:IsDestructable() end
function s.condition(e,tp) return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_MZONE,0,1,nil) end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
    Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_SZONE)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,1,1,nil)
    if #g==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 then return end
    Duel.ConfirmCards(1-tp,g)
    if Duel.IsExistingMatchingCard(s.bossfilter,tp,LOCATION_GRAVE,0,1,nil)
        and Duel.IsExistingMatchingCard(s.stfilter,tp,0,LOCATION_SZONE,1,nil) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
        local sg=Duel.SelectMatchingCard(tp,s.stfilter,tp,0,LOCATION_SZONE,1,1,nil)
        if #sg>0 then Duel.Destroy(sg,REASON_EFFECT) end
    end
end
