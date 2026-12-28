-- Vergil — The Chair of Motivation
-- Custom Rush Duel | 190019187
local s,id=GetID()
function s.initial_effect(c)

    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_ACTIVATE)
    e:SetDescription(aux.Stringid(id,9))
    e:SetCode(EVENT_FREE_CHAIN)
    e:SetCategory(CATEGORY_DRAW|CATEGORY_SPECIAL_SUMMON)
    e:SetCondition(s.con)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.con(e,tp,eg,ep,ev,re,r,rp)
    return Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsCode(190019180) end,tp,LOCATION_MZONE,0,1,nil)
end
function s.sf(c,e,tp) return (c:IsCode(190019184) or c:GetOriginalCode()==190019184) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.revive(e,tp,loc,oploc,max)
    local ft=math.min(max or 1,Duel.GetLocationCount(tp,LOCATION_MZONE))
    if ft<=0 then return 0 end
    local g=Duel.GetMatchingGroup(s.sf,tp,loc,oploc,nil,e,tp)
    if #g==0 then return 0 end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    return Duel.SpecialSummon(g:Select(tp,1,math.min(ft,#g),nil),0,tp,tp,false,false,POS_FACEUP)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsPlayerCanDraw(tp,2) end
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,2,tp,0)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    if Duel.Draw(tp,2,REASON_EFFECT)==0 then return end
    if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.sf,tp,LOCATION_HAND|LOCATION_GRAVE,0,1,nil,e,tp) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then Duel.BreakEffect() s.revive(e,tp,LOCATION_HAND|LOCATION_GRAVE,0,1) end
end
