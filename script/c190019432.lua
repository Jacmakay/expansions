-- Fear's Eternal Nightmare (190019432)
-- Normal Spell
-- [REQUIREMENT] Shuffle 2 DARK monsters from your GY into the Deck.
-- [EFFECT] Special Summon 1 DARK Zombie/Spellcaster from your GY in face-up
-- Defense Position. Then, you may Set 1 face-up monster on either field.
local s,id=GetID()
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON|CATEGORY_POSITION)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetDescription(aux.Stringid(id,9))
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCost(s.cost)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end
function s.darkfilter(c)
    return c:IsMonster() and c:IsAttribute(ATTRIBUTE_DARK) and c:IsAbleToDeckAsCost()
end
function s.spfilter(c,e,tp)
    return c:IsMonster() and c:IsAttribute(ATTRIBUTE_DARK)
        and (c:IsRace(RACE_ZOMBIE) or c:IsRace(RACE_SPELLCASTER))
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
function s.posfilter(c) return c:IsFaceup() and c:IsCanTurnSet() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        -- There must be at least three DARK monsters: two to recycle and
        -- at least one eligible monster left over to Special Summon.
        return Duel.GetMatchingGroupCount(s.darkfilter,tp,LOCATION_GRAVE,0,nil)>=3
            and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local g=Duel.SelectMatchingCard(tp,s.darkfilter,tp,LOCATION_GRAVE,0,2,2,nil)
    if #g==2 then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST) end
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
    Duel.SetPossibleOperationInfo(0,CATEGORY_POSITION,nil,1,PLAYER_ALL,LOCATION_MZONE)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    local filter=aux.NecroValleyFilter(s.spfilter)
    if not Duel.IsExistingMatchingCard(filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
    if #g==0 or Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)==0 then return end
    if Duel.IsExistingMatchingCard(s.posfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
        and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
        local sg=Duel.SelectMatchingCard(tp,s.posfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
        if #sg>0 then Duel.ChangePosition(sg,POS_FACEDOWN_DEFENSE) end
    end
end
