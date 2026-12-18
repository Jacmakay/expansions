-- Stardust Trail of Zero Finality
-- Dawn of Destruction Zero | TCG/OCG custom | 190019702
local s,id=GetID()
local SET_SHOOTING=0xa50
s.listed_series={0xa3,SET_SHOOTING}
s.listed_names={44508094,24696097}
function s.initial_effect(c)
    s.setzero(c,LOCATION_GRAVE)
    local a=Effect.CreateEffect(c)
    a:SetDescription(aux.Stringid(id,0))
    a:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
    a:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
    a:SetProperty(EFFECT_FLAG_DELAY)
    a:SetCode(EVENT_SUMMON_SUCCESS)
    a:SetCountLimit(1,id)
    a:SetTarget(s.thtg)
    a:SetOperation(s.thop)
    c:RegisterEffect(a)
    local a2=a:Clone()
    a2:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(a2)
    local b=Effect.CreateEffect(c)
    b:SetDescription(aux.Stringid(id,1))
    b:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_DISABLE)
    b:SetType(EFFECT_TYPE_IGNITION)
    b:SetRange(LOCATION_MZONE)
    b:SetCountLimit(1,{id,1})
    b:SetCost(s.cost)
    b:SetTarget(s.sptg)
    b:SetOperation(s.spop)
    c:RegisterEffect(b)
end
-- Non-positive levels require an explicit EFFECT_ALLOW_NEGATIVE in ocgcore.
function s.setzero(c,range)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CANNOT_DISABLE)
    e:SetRange(range)
    e:SetCode(EFFECT_ALLOW_NEGATIVE)
    e:SetValue(1)
    c:RegisterEffect(e)
    local e2=e:Clone()
    e2:SetCode(EFFECT_CHANGE_LEVEL_FINAL)
    e2:SetValue(0)
    c:RegisterEffect(e2)
end
-- Custom archetype membership from CDB setcodes; keep legacy official cards eligible.
function s.shooting(c)
    return c:IsSetCard(SET_SHOOTING)
        or c:IsCode(24696097,35952884,40939228,68431965,63180841,33897356,47264717)
end
function s.family(c)
    return c:IsSetCard(0xa3) or s.shooting(c)
        or c:IsCode(190019702,190019703,190019705)
end
function s.mentions(c)
    return c:ListsCode(44508094)
end

function s.thfilter(c)
    if not c:IsAbleToHand() then return false end
    if s.shooting(c) then return true end
    -- Legacy fallback for Overlimit if an older CDB is still installed.
    if c:GetOriginalCode()==190019710 or c:IsCode(190019710) then return true end
    return s.mentions(c)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return e:GetHandler():IsReleasable() end
    Duel.Release(e:GetHandler(),REASON_COST)
end
function s.spfilter(c,e,tp,rel)
    return c:IsCode(24696097) and Duel.GetLocationCountFromEx(tp,tp,rel,c)>0
        and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,e:GetHandler()) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,nil)
    local tc=g:GetFirst()
    if tc and Duel.SpecialSummon(tc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)>0 then
        tc:CompleteProcedure()
        local d=Effect.CreateEffect(e:GetHandler())
        d:SetType(EFFECT_TYPE_SINGLE)
        d:SetCode(EFFECT_DISABLE)
        d:SetReset(RESET_EVENT|RESETS_STANDARD)
        tc:RegisterEffect(d)
        local d2=d:Clone()
        d2:SetCode(EFFECT_DISABLE_EFFECT)
        tc:RegisterEffect(d2)
    end
end
