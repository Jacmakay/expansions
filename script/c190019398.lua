--Dominus Emperor – Ascended Finality
--Creation Pack 3 Over Tempest | Rush Duel
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_CANNOT_TO_DECK then slot=7
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019398,slot))
 return e
end
local RULER=190019093
local WOTA=190019095
s.listed_names={RULER,WOTA}
s.material={RULER,WOTA}
function s.initial_effect(c)
    c:EnableReviveLimit()
    Fusion.AddProcMix(c,false,true,RULER,WOTA)
    Fusion.AddContactProc(c,s.contactfilter,s.contactop,nil,nil,SUMMON_TYPE_FUSION)
    local p=Effect.CreateEffect(c)
    p:SetType(EFFECT_TYPE_SINGLE)
    p:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
    p:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    p:SetRange(LOCATION_MZONE)
    p:SetValue(s.indval)
    c:RegisterEffect(packProtectionHint(p))
    local q=p:Clone()
    q:SetCode(EFFECT_CANNOT_TO_DECK)
    q:SetValue(s.retval)
    c:RegisterEffect(packProtectionHint(q))
    local e=Effect.CreateEffect(c)
    e:SetDescription(aux.Stringid(id,0))
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetRange(LOCATION_MZONE)
    e:SetCountLimit(1)
    e:SetCategory(CATEGORY_TODECK|CATEGORY_ATKCHANGE)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.indval(e,re,rp)
    return rp~=e:GetHandlerPlayer()
end
-- Current core passes (effect, card, player, reason, reason_effect).
function s.retval(e,c,p,r,re)
    return (r&REASON_EFFECT)~=0 and re~=nil and p==1-e:GetHandlerPlayer()
end
function s.contactfilter(tp)
    return Duel.GetMatchingGroup(aux.FaceupFilter(Card.IsAbleToDeckOrExtraAsCost),tp,LOCATION_MZONE,0,nil)
end
function s.contactop(g,tp,c)
    Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION)
end
function s.recfilter(c)
    return c:IsMonster() and c:IsAbleToDeckOrExtraAsCost()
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
function s.filter(c)
    return c:IsNotMaximumModeSide() and (c:IsAbleToDeck() or c:IsAbleToExtra())
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,0,LOCATION_ONFIELD,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    if not s.pay(tp) then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local g=Duel.SelectMatchingCard(tp,s.filter,tp,0,LOCATION_ONFIELD,1,3,nil)
    if #g==0 then return end
    Duel.HintSelection(g)
    Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
    local ct=g:FilterCount(Card.IsLocation,nil,LOCATION_DECK|LOCATION_EXTRA)
    local c=e:GetHandler()
    if ct>0 and c:IsRelateToEffect(e) and c:IsFaceup() then
        local a=Effect.CreateEffect(c)
        a:SetType(EFFECT_TYPE_SINGLE)
        a:SetCode(EFFECT_UPDATE_ATTACK)
        a:SetValue(1000*ct)
        a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
        c:RegisterEffect(a)
    end
end
