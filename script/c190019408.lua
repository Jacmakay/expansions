-- Tides Prismatic Current (190019408)
-- Normal Spell
-- [REQUIREMENT] Shuffle 2 WATER Cyberse monsters from your GY into Deck.
-- [EFFECT] Draw 2; then send 1 card from your hand to GY. If you have a
-- face-up Level 8+ WATER Cyberse, you may destroy an opposing Spell/Trap.
local s,id=GetID()
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_TODECK|CATEGORY_DRAW|CATEGORY_TOGRAVE|CATEGORY_DESTROY)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetDescription(aux.Stringid(id,9))
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCost(s.cost)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end
function s.deckfilter(c)
    return c:IsMonster() and c:IsAttribute(ATTRIBUTE_WATER) and c:IsRace(RACE_CYBERSE)
        and c:IsAbleToDeckAsCost()
end
function s.bossfilter(c)
    return c:IsFaceup() and c:IsMonster() and c:IsLevelAbove(8)
        and c:IsAttribute(ATTRIBUTE_WATER) and c:IsRace(RACE_CYBERSE)
end
function s.handfilter(c) return c:IsAbleToGrave() end
function s.stfilter(c) return c:IsSpellTrap() and c:IsDestructable() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetMatchingGroupCount(s.deckfilter,tp,LOCATION_GRAVE,0,nil)>=2 end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local g=Duel.SelectMatchingCard(tp,s.deckfilter,tp,LOCATION_GRAVE,0,2,2,nil)
    if #g==2 then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST) end
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    -- The Requirement recycles two monsters, so the Deck can be empty before it.
    if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)+2>=2 end
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
    Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND)
    Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_SZONE)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    if Duel.Draw(tp,2,REASON_EFFECT)~=2 then return end
    if not Duel.IsExistingMatchingCard(s.handfilter,tp,LOCATION_HAND,0,1,nil) then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g=Duel.SelectMatchingCard(tp,s.handfilter,tp,LOCATION_HAND,0,1,1,nil)
    if #g==0 or Duel.SendtoGrave(g,REASON_EFFECT)==0 then return end
    if Duel.IsExistingMatchingCard(s.bossfilter,tp,LOCATION_MZONE,0,1,nil)
        and Duel.IsExistingMatchingCard(s.stfilter,tp,0,LOCATION_SZONE,1,nil)
        and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
        local sg=Duel.SelectMatchingCard(tp,s.stfilter,tp,0,LOCATION_SZONE,1,1,nil)
        if #sg>0 then Duel.Destroy(sg,REASON_EFFECT) end
    end
end
