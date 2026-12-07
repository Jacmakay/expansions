--I AM Vingolf The one true Ruler
--Creation Pack 3 Over Tempest | Rush Duel
local s,id=GetID()
local EMPEROR=190019091
local WOTA=190019095
s.listed_names={EMPEROR,190019097,190019099,190019092,WOTA}
function s.initial_effect(c)
    local n=Effect.CreateEffect(c)
    n:SetType(EFFECT_TYPE_SINGLE)
    n:SetCode(EFFECT_CHANGE_CODE)
    n:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    n:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
    n:SetValue(EMPEROR)
    c:RegisterEffect(n)
    local e=Effect.CreateEffect(c)
    e:SetDescription(aux.Stringid(id,0))
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetRange(LOCATION_MZONE)
    e:SetCountLimit(1)
    e:SetCategory(CATEGORY_TOHAND|CATEGORY_SPECIAL_SUMMON)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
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
function s.revive(tp,e,filter)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
    if not Duel.IsExistingMatchingCard(filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) then return false end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
    return #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0
end
function s.filter(c)
    return c:IsCode(190019097,190019099,190019092) and c:IsAbleToHand()
end
function s.spfilter(c,e,tp)
    return c:IsCode(WOTA) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_GRAVE,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    if Duel.DiscardDeck(tp,2,REASON_COST)~=2 then return end
    if s.recover(tp,s.filter,nil) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
        and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
        Duel.BreakEffect()
        s.revive(tp,e,s.spfilter)
    end
end
