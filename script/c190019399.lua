--What do you Gloria fodder call it again? Ah Overlimit
--Creation Pack 3 Over Tempest | Rush Duel
local s,id=GetID()
local CELESTIAL=RACE_CELESTIALWARRIOR or 0x40000000
function s.initial_effect(c)
    local e=Effect.CreateEffect(c)
    e:SetDescription(aux.Stringid(id,0))
    e:SetType(EFFECT_TYPE_ACTIVATE)
    e:SetCode(EVENT_FREE_CHAIN)
    e:SetCategory(CATEGORY_ATKCHANGE)
    e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.recfilter(c)
    return c:IsAbleToDeckOrExtraAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.recfilter,tp,LOCATION_GRAVE,0,3,nil) end
end
function s.pay(tp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local g=Duel.SelectMatchingCard(tp,s.recfilter,tp,LOCATION_GRAVE,0,3,3,nil)
    if #g~=3 then return false end
    Duel.HintSelection(g)
    Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
    return g:FilterCount(Card.IsLocation,nil,LOCATION_DECK|LOCATION_EXTRA)==3
end
function s.filter(c)
    return c:IsFaceup() and c:IsLevelAbove(10) and c:IsRace(CELESTIAL)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_MZONE,0,1,nil) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    if not s.pay(tp) then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
    local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
    local tc=g:GetFirst()
    if not tc then return end
    Duel.HintSelection(g)
    local a=Effect.CreateEffect(e:GetHandler())
    a:SetType(EFFECT_TYPE_SINGLE)
    a:SetCode(EFFECT_SET_ATTACK_FINAL)
    a:SetValue(tc:GetAttack()*2)
    a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
    tc:RegisterEffect(a)
    local b=a:Clone()
    b:SetCode(EFFECT_EXTRA_ATTACK)
    b:SetValue(2)
    tc:RegisterEffect(b)
end
