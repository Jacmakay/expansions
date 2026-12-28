-- Vergil: Devil Trigger
-- Custom Rush Duel | 190019185
local s,id=GetID()
function s.initial_effect(c)
    local es=Effect.CreateEffect(c)
    es:SetType(EFFECT_TYPE_FIELD)
    es:SetCode(EFFECT_SPSUMMON_PROC)
    es:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    es:SetRange(LOCATION_HAND)
    es:SetCondition(s.spcon)
    es:SetOperation(s.spcost)
    c:RegisterEffect(es)
    local ec=Effect.CreateEffect(c)
    ec:SetType(EFFECT_TYPE_SINGLE)
    ec:SetCode(EFFECT_CHANGE_CODE)
    ec:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    ec:SetRange(LOCATION_MZONE)
    ec:SetValue(190019180)
    c:RegisterEffect(ec)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetDescription(aux.Stringid(id,9))
    e:SetRange(LOCATION_MZONE)
    e:SetCountLimit(1)
    e:SetCategory(CATEGORY_DESTROY|CATEGORY_SPECIAL_SUMMON)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.spfilter(c) return c:IsFaceup() and c:IsCode(190019180) and c:IsAbleToGraveAsCost() end
function s.spcon(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_MZONE,0,1,nil)
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,c)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_MZONE,0,1,1,nil),REASON_COST)
end
function s.cf(c) return (c:IsMonster()) and c:IsAbleToDeckOrExtraAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,2,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.sf(c,e,tp) return (c:IsCode(190019184,190019214)) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.revive(e,tp,loc,oploc,max)
    local ft=math.min(max or 1,Duel.GetLocationCount(tp,LOCATION_MZONE))
    if ft<=0 then return 0 end
    local g=Duel.GetMatchingGroup(s.sf,tp,loc,oploc,nil,e,tp)
    if #g==0 then return 0 end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    return Duel.SpecialSummon(g:Select(tp,1,math.min(ft,#g),nil),0,tp,tp,false,false,POS_FACEUP)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDestructable,tp,0,LOCATION_SZONE,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_SZONE)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
    local g=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,0,LOCATION_SZONE,1,1,nil)
    if #g==0 or Duel.Destroy(g,REASON_EFFECT)==0 then return end
    if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.sf,tp,LOCATION_GRAVE,0,1,nil,e,tp) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then Duel.BreakEffect() s.revive(e,tp,LOCATION_GRAVE,0,1) end
end
