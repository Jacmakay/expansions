-- Hōgyoku of Terminus
-- Custom Rush Duel | 190019160
local s,id=GetID()
function s.initial_effect(c)
    local es=Effect.CreateEffect(c)
    es:SetType(EFFECT_TYPE_FIELD)
    es:SetCode(EFFECT_SPSUMMON_PROC)
    es:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    es:SetRange(LOCATION_HAND)
    es:SetCondition(s.spcon)

    c:RegisterEffect(es)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetDescription(aux.Stringid(id,9))
    e:SetRange(LOCATION_MZONE)
    e:SetCountLimit(1)
    e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.spfilter(c) return c:IsCode(190019156) end
function s.spcon(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil)
end
function s.cf(c) return (c:IsSpell()) and c:IsAbleToDeckOrExtraAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,2,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.sf(c,e,tp) return (c:IsCode(190019156)) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.revive(e,tp,loc,oploc,max)
    local ft=math.min(max or 1,Duel.GetLocationCount(tp,LOCATION_MZONE))
    if ft<=0 then return 0 end
    local g=Duel.GetMatchingGroup(s.sf,tp,loc,oploc,nil,e,tp)
    if #g==0 then return 0 end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    return Duel.SpecialSummon(g:Select(tp,1,math.min(ft,#g),nil),0,tp,tp,false,false,POS_FACEUP)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.sf,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
end
function s.fus(c,e,tp,mg)
    return c:IsType(TYPE_FUSION) and ((RACE_SPIRIT and c:IsRace(RACE_SPIRIT)) or c:IsCode(190019158,190019161)) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(mg,nil,tp)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    if s.revive(e,tp,LOCATION_GRAVE,0,1)==0 then return end
    local mg=Duel.GetFusionMaterial(tp):Filter(function(c) return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsAbleToGrave() and not c:IsImmuneToEffect(e) end,nil)
    local fg=Duel.GetMatchingGroup(s.fus,tp,LOCATION_EXTRA,0,nil,e,tp,mg)
    if #fg==0 or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
    Duel.BreakEffect()
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local fc=fg:Select(tp,1,1,nil):GetFirst()
    local mat=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp)
    if #mat==0 then return end
    fc:SetMaterial(mat)
    if Duel.SendtoGrave(mat,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)==0 then return end
    if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then fc:CompleteProcedure() end
end
