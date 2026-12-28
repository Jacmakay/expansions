-- Infinity Requiem (190019418)
-- Normal Spell
-- [REQUIREMENT] Shuffle 3 monsters from your GY into the Deck.
-- [EFFECT] Destroy 1 face-up opposing monster. If you control a face-up
-- "Harbinger of Infinity Anima" (190019212), inflict 500 damage.
local s,id=GetID()
local ANIMA=190019212
s.listed_names={ANIMA}
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_TODECK|CATEGORY_DESTROY|CATEGORY_DAMAGE)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetDescription(aux.Stringid(id,9))
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCost(s.cost)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end
function s.deckfilter(c) return c:IsMonster() and c:IsAbleToDeckAsCost() end
function s.desfilter(c) return c:IsFaceup() and c:IsMonster() and c:IsDestructable() end
function s.animafilter(c) return c:IsFaceup() and c:IsCode(ANIMA) end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetMatchingGroupCount(s.deckfilter,tp,LOCATION_GRAVE,0,nil)>=3 end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local g=Duel.SelectMatchingCard(tp,s.deckfilter,tp,LOCATION_GRAVE,0,3,3,nil)
    if #g==3 then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST) end
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.desfilter,tp,0,LOCATION_MZONE,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_MZONE)
    Duel.SetPossibleOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,500)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
    local g=Duel.SelectMatchingCard(tp,s.desfilter,tp,0,LOCATION_MZONE,1,1,nil)
    if #g==0 then return end
    Duel.Destroy(g,REASON_EFFECT)
    if Duel.IsExistingMatchingCard(s.animafilter,tp,LOCATION_MZONE,0,1,nil) then
        Duel.Damage(1-tp,500,REASON_EFFECT)
    end
end
