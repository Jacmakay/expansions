-- Shooting Stardust Phantom Zero
-- Dawn of Destruction Zero | TCG/OCG custom | 190019704
local s,id=GetID()
local SET_SHOOTING=0xa50
s.listed_series={0xa3,SET_SHOOTING}
function s.initial_effect(c)
    s.setzero(c,LOCATION_GRAVE)
    local a=Effect.CreateEffect(c)
    a:SetDescription(aux.Stringid(id,0))
    a:SetCategory(CATEGORY_SPECIAL_SUMMON)
    a:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
    a:SetCode(EVENT_TO_GRAVE)
    a:SetProperty(EFFECT_FLAG_DELAY)
    a:SetCountLimit(1,id)
    a:SetTarget(s.revtg)
    a:SetOperation(s.revop)
    c:RegisterEffect(a)
    local b=Effect.CreateEffect(c)
    b:SetDescription(aux.Stringid(id,1))
    b:SetCategory(CATEGORY_SPECIAL_SUMMON)
    b:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
    b:SetCode(EVENT_REMOVE)
    b:SetProperty(EFFECT_FLAG_DELAY)
    b:SetRange(LOCATION_HAND|LOCATION_GRAVE|LOCATION_REMOVED)
    b:SetCountLimit(1,{id,1})
    b:SetCondition(s.spcon)
    b:SetTarget(s.sptg)
    b:SetOperation(s.spop)
    c:RegisterEffect(b)
    local f=Fusion.CreateSummonEff(c,function(tc) return tc:IsRace(RACE_DRAGON) end)
    f:SetDescription(aux.Stringid(id,2))
    f:SetType(EFFECT_TYPE_QUICK_O)
    f:SetCode(EVENT_FREE_CHAIN)
    f:SetRange(LOCATION_MZONE)
    f:SetCountLimit(1,{id,2})
    f:SetCondition(function() local ph=Duel.GetCurrentPhase() return ph==PHASE_MAIN1 or ph==PHASE_MAIN2 end)
    c:RegisterEffect(f)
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
function s.iszero(c)
    return c:IsMonster() and c:HasLevel() and c:GetLevel()==0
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

function s.public(c)
    return not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()
end
function s.revfilter(c,e,tp)
    return c:IsMonster() and s.family(c) and not c:IsCode(id) and s.public(c)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.revtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.revfilter),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil,e,tp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE|LOCATION_REMOVED)
end
function s.revop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.revfilter),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil,e,tp)
    if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
function s.prevdragon(c,tp)
    return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousPosition(POS_FACEUP)
        and c:IsPreviousControler(tp) and c:GetPreviousRaceOnField()&RACE_DRAGON~=0
        and c:GetPreviousTypeOnField()&TYPE_SYNCHRO~=0
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
    return s.public(e:GetHandler()) and eg:IsExists(s.prevdragon,1,nil,tp)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,c:GetLocation())
    Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE|LOCATION_REMOVED)
end
function s.zerorev(c,e,tp)
    return s.public(c) and s.iszero(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 or not c:IsRelateToEffect(e)
        or not s.public(c) or not aux.NecroValleyFilter(Card.IsCanBeSpecialSummoned)(c,e,0,tp,false,false) then return end
    if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end
    if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.zerorev),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil,e,tp)
        and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
        Duel.BreakEffect()
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.zerorev),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil,e,tp)
        if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
    end
end
