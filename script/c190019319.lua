--U-T-W Lugh's Weapon's Mode : IF
--Creation Pack 3 Over Tempest | Rush Duel
local s,id=GetID()
local DRAGIAS=160302001
local CHOP=190019318
local JEST=160017058
s.listed_names={DRAGIAS,CHOP,JEST}
s.material={DRAGIAS}
function s.initial_effect(c)
    c:EnableReviveLimit()
    Fusion.AddProcMix(c,false,true,DRAGIAS,aux.FilterBoolFunctionEx(Card.IsRace,RACE_GALAXY))
    Fusion.AddContactProc(c,s.contactfilter,s.contactop,nil,nil,SUMMON_TYPE_FUSION)
    local e=Effect.CreateEffect(c)
    e:SetDescription(aux.Stringid(id,0))
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetRange(LOCATION_MZONE)
    e:SetCountLimit(1)
    e:SetCategory(CATEGORY_DESTROY|CATEGORY_TOHAND|CATEGORY_SPECIAL_SUMMON)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.contactfilter(tp)
    return Duel.GetMatchingGroup(aux.FaceupFilter(Card.IsAbleToDeckOrExtraAsCost),tp,LOCATION_MZONE,0,nil)
end
function s.contactop(g,tp,c)
    Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION)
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
function s.revive(tp,e,filter)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
    if not Duel.IsExistingMatchingCard(filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) then return false end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
    return #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0
end
function s.recfilter(c)
    return c:IsMonster() and c:IsRace(RACE_DRAGON|RACE_GALAXY) and c:IsAbleToDeckOrExtraAsCost()
end
function s.spfilter(c,e,tp)
    return c:IsRace(RACE_GALAXY) and c:IsDefense(2600)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.canrevive(e,tp,excluded)
    return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,excluded,e,tp)
end
function s.costcheck(sg,e,tp,mg)
    return Duel.IsExistingMatchingCard(s.destroyfilter,tp,0,LOCATION_ONFIELD,1,nil)
        or s.canrevive(e,tp,sg)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        local g=Duel.GetMatchingGroup(s.recfilter,tp,LOCATION_GRAVE,0,nil)
        return aux.SelectUnselectGroup(g,e,tp,2,2,s.costcheck,0)
    end
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.destroyfilter,tp,0,LOCATION_ONFIELD,1,nil)
        or s.canrevive(e,tp,nil) end
end
function s.chop(c)
    return c:IsCode(CHOP) and c:IsAbleToHand()
end
function s.jest(c)
    return c:IsCode(JEST) and c:IsAbleToHand()
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(s.recfilter,tp,LOCATION_GRAVE,0,nil)
    if not aux.SelectUnselectGroup(g,e,tp,2,2,s.costcheck,0) then return end
    local sg=aux.SelectUnselectGroup(g,e,tp,2,2,s.costcheck,1,tp,HINTMSG_TODECK)
    if #sg~=2 then return end
    Duel.HintSelection(sg)
    Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
    if sg:FilterCount(Card.IsLocation,nil,LOCATION_DECK|LOCATION_EXTRA)~=2 then return end
    local d=Duel.IsExistingMatchingCard(s.destroyfilter,tp,0,LOCATION_ONFIELD,1,nil)
    local r=s.canrevive(e,tp,nil)
    if not d and not r then return end
    local opt=0
    if d and r then opt=Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1))
    elseif r then opt=1 end
    if opt==0 then
        if s.destroyone(tp,s.destroyfilter) then
            Duel.BreakEffect()
            if s.recover(tp,s.chop,2) then
                local c=e:GetHandler()
                if c:IsFaceup() and c:IsRelateToEffect(e) then
                    local n=Effect.CreateEffect(c)
                    n:SetType(EFFECT_TYPE_SINGLE)
                    n:SetCode(EFFECT_CHANGE_CODE)
                    n:SetValue(DRAGIAS)
                    n:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
                    c:RegisterEffect(n)
                end
            end
        end
    elseif s.revive(tp,e,s.spfilter) then
        Duel.BreakEffect()
        s.recover(tp,s.jest,3)
    end
end
