--Lugh Transcendent Ryu Force
--Creation Pack 3 Over Tempest | Rush Duel
local s,id=GetID()
local DRAGIAS=160302001
local PERFECT=190019315
local CHOP=190019318
s.listed_names={DRAGIAS,PERFECT,CHOP}
function s.initial_effect(c)
    local n=Effect.CreateEffect(c)
    n:SetType(EFFECT_TYPE_SINGLE)
    n:SetCode(EFFECT_CHANGE_CODE)
    n:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    n:SetRange(LOCATION_MZONE)
    n:SetValue(DRAGIAS)
    c:RegisterEffect(n)
    local p=Effect.CreateEffect(c)
    p:SetType(EFFECT_TYPE_FIELD)
    p:SetCode(EFFECT_SPSUMMON_PROC)
    p:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    p:SetRange(LOCATION_HAND)
    p:SetCondition(s.spcon)
    p:SetTarget(s.sptg)
    p:SetOperation(s.spop)
    c:RegisterEffect(p)
    local e=Effect.CreateEffect(c)
    e:SetDescription(aux.Stringid(id,0))
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetRange(LOCATION_MZONE)
    e:SetCountLimit(1)
    e:SetCategory(CATEGORY_DESTROY|CATEGORY_TOHAND|CATEGORY_ATKCHANGE)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.spfilter(c,tp)
    return c:IsFaceup() and c:GetOriginalCode()==PERFECT and c:IsAbleToGraveAsCost()
        and Duel.GetMZoneCount(tp,c)>0
end
function s.spcon(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_MZONE,0,1,nil,tp)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_MZONE,0,1,1,nil,tp)
    if #g==0 then return false end
    g:KeepAlive()
    e:SetLabelObject(g)
    return true
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
    local g=e:GetLabelObject()
    if not g then return end
    Duel.SendtoGrave(g,REASON_COST)
    g:DeleteGroup()
end
function s.recfilter(c)
    return c:IsMonster() and c:IsRace(RACE_DRAGON) and c:IsAbleToDeckOrExtraAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.recfilter,tp,LOCATION_GRAVE,0,2,nil) end
end
function s.pay(tp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local g=Duel.SelectMatchingCard(tp,s.recfilter,tp,LOCATION_GRAVE,0,2,2,nil)
    if #g~=2 then return false end
    Duel.HintSelection(g)
    Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
    return g:FilterCount(Card.IsLocation,nil,LOCATION_DECK|LOCATION_EXTRA)==2
end
function s.destroyfilter(c)
    return c:IsNotMaximumModeSide()
end
function s.destroyone(tp,filter)
    if not Duel.IsExistingMatchingCard(filter,tp,0,LOCATION_ONFIELD,1,nil) then return false end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
    local g=Duel.SelectMatchingCard(tp,filter,tp,0,LOCATION_ONFIELD,1,1,nil)
    if #g==0 then return false end
    Duel.HintSelection(g)
    return Duel.Destroy(g,REASON_EFFECT)>0
end
function s.recover(tp,filter,optional)
    if not Duel.IsExistingMatchingCard(filter,tp,LOCATION_GRAVE,0,1,nil) then return false end
    if optional and not Duel.SelectYesNo(tp,aux.Stringid(id,optional)) then return false end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,filter,tp,LOCATION_GRAVE,0,1,1,nil)
    if #g==0 then return false end
    local tc=g:GetFirst()
    Duel.SendtoHand(tc,nil,REASON_EFFECT)
    if tc:IsLocation(LOCATION_HAND) then Duel.ConfirmCards(1-tp,tc) return true end
    return false
end
function s.chop(c)
    return c:IsCode(CHOP) and c:IsAbleToHand()
end
function s.stfilter(c)
    return c:IsType(TYPE_SPELL|TYPE_TRAP) and c:IsNotMaximumModeSide()
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    if not s.pay(tp) then return end
    local c=e:GetHandler()
    local opt=1
    if Duel.IsExistingMatchingCard(s.destroyfilter,tp,0,LOCATION_ONFIELD,1,nil) then
        opt=Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1))
    end
    if opt==0 then
        if s.destroyone(tp,s.destroyfilter) then
            Duel.BreakEffect()
            s.recover(tp,s.chop,2)
        end
    else
        if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
        local a=Effect.CreateEffect(c)
        a:SetType(EFFECT_TYPE_SINGLE)
        a:SetCode(EFFECT_UPDATE_ATTACK)
        a:SetValue(1500)
        a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_OPPO_TURN,1)
        c:RegisterEffect(a)
        if Duel.IsExistingMatchingCard(s.stfilter,tp,0,LOCATION_ONFIELD,1,nil)
            and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
            Duel.BreakEffect()
            s.destroyone(tp,s.stfilter)
        end
    end
end
