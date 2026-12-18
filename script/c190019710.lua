-- Shooting Stardust Overlimit
-- Dawn of Destruction Zero | TCG/OCG custom | 190019710
local s,id=GetID()
local SET_SHOOTING=0xa50
s.listed_series={0xa3,0x3f,SET_SHOOTING}
function s.initial_effect(c)
    local a=Effect.CreateEffect(c)
    a:SetDescription(aux.Stringid(id,0))
    a:SetType(EFFECT_TYPE_ACTIVATE)
    a:SetCode(EVENT_FREE_CHAIN)
    a:SetCountLimit(1,id)
    a:SetTarget(s.acttg)
    a:SetOperation(s.actop)
    c:RegisterEffect(a)
    local b=Effect.CreateEffect(c)
    b:SetType(EFFECT_TYPE_FIELD)
    b:SetCode(EFFECT_UPDATE_ATTACK)
    b:SetRange(LOCATION_SZONE)
    b:SetTargetRange(LOCATION_MZONE,0)
    b:SetTarget(function(e,c) return c:IsRace(RACE_DRAGON) and c:IsType(TYPE_SYNCHRO) end)
    b:SetValue(500)
    c:RegisterEffect(b)
    local p=Effect.CreateEffect(c)
    p:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
    p:SetCode(EVENT_CHAINING)
    p:SetRange(LOCATION_SZONE)
    p:SetCondition(s.chaincon)
    p:SetOperation(s.chainop)
    c:RegisterEffect(p)
    local d=Effect.CreateEffect(c)
    d:SetDescription(aux.Stringid(id,1))
    d:SetCategory(CATEGORY_SPECIAL_SUMMON)
    d:SetType(EFFECT_TYPE_IGNITION)
    d:SetRange(LOCATION_SZONE)
    d:SetCountLimit(1,{id,1})
    d:SetTarget(s.revtg)
    d:SetOperation(s.revop)
    c:RegisterEffect(d)
    local f=Effect.CreateEffect(c)
    f:SetDescription(aux.Stringid(id,2))
    f:SetCategory(CATEGORY_DRAW)
    f:SetType(EFFECT_TYPE_IGNITION)
    f:SetRange(LOCATION_SZONE)
    f:SetCountLimit(1,{id,2})
    f:SetCost(s.drawcost)
    f:SetTarget(s.drawtg)
    f:SetOperation(s.drawop)
    c:RegisterEffect(f)
end
-- Custom archetype membership from CDB setcodes; keep legacy official cards eligible.
function s.shooting(c)
    return c:IsSetCard(SET_SHOOTING)
        or c:IsCode(24696097,35952884,40939228,68431965,63180841,33897356,47264717)
end
function s.search(c)
    return c:IsMonster() and (c:IsSetCard(0xa3) or s.shooting(c)
        or (c:IsSetCard(0x3f) and c:IsType(TYPE_TUNER))) and c:IsAbleToHand()
end
function s.acttg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    if Duel.IsExistingMatchingCard(s.search,tp,LOCATION_DECK,0,1,nil)
        and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
        e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
        e:SetLabel(1)
        Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
    else e:SetCategory(0) e:SetLabel(0) end
end
function s.actop(e,tp,eg,ep,ev,re,r,rp)
    if e:GetLabel()~=1 or not e:GetHandler():IsRelateToEffect(e) then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,s.search,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.zero(c)
    return c:IsMonster() and c:HasLevel() and c:GetLevel()==0
end
function s.chaincon(e,tp,eg,ep,ev,re,r,rp)
    if ep~=tp or not re:IsActiveType(TYPE_MONSTER) then return false end
    local c=re:GetHandler()
    return c:IsSetCard(0xa3) or s.zero(c)
end
function s.chainop(e,tp,eg,ep,ev,re,r,rp)
    -- Only the controller of the protected activation may directly respond to it.
    Duel.SetChainLimit(function(_,activating_player,responding_player)
        return responding_player==activating_player
    end)
end
function s.revfilter(c,e,tp)
    return s.zero(c) and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.revtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.revfilter),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil,e,tp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE|LOCATION_REMOVED)
end
function s.revop(e,tp,eg,ep,ev,re,r,rp)
    if not e:GetHandler():IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.revfilter),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil,e,tp)
    if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
function s.drawfilter(c)
    return c:IsFaceup() and c:IsMonster() and c:IsAbleToDeckAsCost()
end
function s.drawcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.drawfilter,tp,LOCATION_REMOVED,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local g=Duel.SelectMatchingCard(tp,s.drawfilter,tp,LOCATION_REMOVED,0,1,3,nil)
    Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.drawtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drawop(e,tp,eg,ep,ev,re,r,rp)
    if e:GetHandler():IsRelateToEffect(e) then Duel.Draw(tp,1,REASON_EFFECT) end
end
