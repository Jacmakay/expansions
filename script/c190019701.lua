-- Shooting Stardust Zero
-- Dawn of Destruction Zero | TCG/OCG custom | 190019701
local s,id=GetID()
local SET_SHOOTING=0xa50
s.listed_series={0xa3,SET_SHOOTING}
function s.initial_effect(c)
    c:EnableReviveLimit()
    s.setzero(c,LOCATION_HAND|LOCATION_DECK|LOCATION_MZONE|LOCATION_GRAVE|LOCATION_REMOVED)
    local p=Effect.CreateEffect(c)
    p:SetType(EFFECT_TYPE_FIELD)
    p:SetCode(EFFECT_SPSUMMON_PROC)
    p:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    p:SetRange(LOCATION_HAND)
    p:SetCountLimit(1,id)
    p:SetCondition(s.spcon)
    p:SetOperation(s.spop)
    c:RegisterEffect(p)
    local sl=Effect.CreateEffect(c)
    sl:SetType(EFFECT_TYPE_SINGLE)
    sl:SetCode(EFFECT_SPSUMMON_CONDITION)
    sl:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
    sl:SetValue(function(e,se,sp,st)
        local c=e:GetHandler()
        if c:IsLocation(LOCATION_DECK) then return false end
        return not c:IsLocation(LOCATION_HAND) or not se or se:GetHandler()==c
    end)
    c:RegisterEffect(sl)
    local a=Effect.CreateEffect(c)
    a:SetDescription(aux.Stringid(id,0))
    a:SetCategory(CATEGORY_SPECIAL_SUMMON)
    a:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
    a:SetProperty(EFFECT_FLAG_DELAY)
    a:SetCode(EVENT_SPSUMMON_SUCCESS)
    a:SetCountLimit(1,{id,1})
    a:SetTarget(s.stg)
    a:SetOperation(s.sop)
    c:RegisterEffect(a)
    local a2=a:Clone()
    a2:SetCode(EVENT_SUMMON_SUCCESS)
    c:RegisterEffect(a2)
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

function s.sendfilter(c)
    return c:IsMonster() and s.family(c) and not c:IsCode(id) and c:IsAbleToGraveAsCost()
end
function s.spcon(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(s.sendfilter,tp,LOCATION_DECK,0,1,nil)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g=Duel.SelectMatchingCard(tp,s.sendfilter,tp,LOCATION_DECK,0,1,1,nil)
    Duel.SendtoGrave(g,REASON_COST)
end
function s.spfilter(c,e,tp)
    return c:IsMonster() and s.family(c) and not c:IsCode(id)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.stg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil,e,tp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.sop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil,e,tp)
    if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
