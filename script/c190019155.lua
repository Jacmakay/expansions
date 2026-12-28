-- Yhwach — Reformed Agent of Terminus
-- Custom Rush Duel | 190019155
local s,id=GetID()
function s.initial_effect(c)

    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetDescription(aux.Stringid(id,9))
    e:SetRange(LOCATION_MZONE)
    e:SetCountLimit(1)
    e:SetCategory(CATEGORY_ATKCHANGE)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
    Duel.DiscardDeck(tp,2,REASON_COST)
end
function s.atk(c,owner,n,final,lasting)
    if not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) then return end
    local e=Effect.CreateEffect(owner)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetCode(final and EFFECT_SET_ATTACK_FINAL or EFFECT_UPDATE_ATTACK)
    e:SetValue(n)
    e:SetReset(RESET_EVENT|RESETS_STANDARD|(lasting and 0 or RESET_PHASE|PHASE_END))
    c:RegisterEffect(e)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetFieldGroupCount(1-tp,LOCATION_DECK,0)>=3 end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetFieldGroupCount(1-tp,LOCATION_DECK,0)<3 then return end
    local g=Duel.GetDecktopGroup(1-tp,3)
    Duel.ConfirmCards(tp,g)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local b=g:Select(tp,1,1,nil)
    Duel.DisableShuffleCheck()
    Duel.SendtoDeck(b,1-tp,SEQ_DECKBOTTOM,REASON_EFFECT)
    Duel.SortDecktop(tp,1-tp,2)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then s.atk(c,c,500,false,false) end
end
