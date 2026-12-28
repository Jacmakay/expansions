-- The Almighty: Future Rewritten
-- Custom Rush Duel | 190019157
local s,id=GetID()
function s.initial_effect(c)

    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_ACTIVATE)
    e:SetDescription(aux.Stringid(id,9))
    e:SetCode(EVENT_FREE_CHAIN)
    e:SetCategory(CATEGORY_TOHAND|CATEGORY_DRAW)
    e:SetCondition(s.con)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.con(e,tp,eg,ep,ev,re,r,rp)
    return Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsCode(190019155) end,tp,LOCATION_MZONE,0,1,nil)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,nil),REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetFieldGroupCount(1-tp,LOCATION_DECK,0)>=5 end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetFieldGroupCount(1-tp,LOCATION_DECK,0)<5 then return end
    local g=Duel.GetDecktopGroup(1-tp,5)
    Duel.ConfirmCards(tp,g)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local tc=g:FilterSelect(tp,Card.IsAbleToHand,1,1,nil):GetFirst()
    if not tc then return end
    Duel.DisableShuffleCheck()
    if Duel.SendtoHand(tc,tp,REASON_EFFECT)==0 then return end
    Duel.ConfirmCards(1-tp,tc)
    Duel.SortDecktop(tp,1-tp,4)
    if Duel.IsPlayerCanDraw(tp,1) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then Duel.BreakEffect() Duel.Draw(tp,1,REASON_EFFECT) end
end
