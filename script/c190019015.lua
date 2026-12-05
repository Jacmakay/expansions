-- Voidvelg Diabolos (190019015) - Rush Duel
-- Reconstructed from the current database text shown in the screenshot.
local s,id=GetID()
function s.initial_effect(c)
    -- Alternative Tribute Summon in Attack Position with 1 Galaxy monster.
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_SUMMON_PROC)
    e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
    e1:SetCondition(s.ntcon)
    e1:SetOperation(s.ntop)
    e1:SetValue(SUMMON_TYPE_ADVANCE or SUMMON_TYPE_TRIBUTE)
    c:RegisterEffect(e1)
    -- Tribute 1 Galaxy; revive 1 Level 8 Galaxy, then optionally Fusion Summon.
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1)
    e2:SetCost(s.cost)
    e2:SetTarget(s.target)
    e2:SetOperation(s.operation)
    c:RegisterEffect(e2)
end
function s.ntmat(c)
    return c:IsRace(RACE_GALAXY)
end
function s.ntcon(e,c,minc,zone)
    if c==nil then return true end
    if minc>1 then return false end
    local tp=c:GetControler()
    local g=Duel.GetTributeGroup(c):Filter(s.ntmat,nil)
    return Duel.CheckTribute(c,1,1,g,tp,zone)
end
function s.ntop(e,tp,eg,ep,ev,re,r,rp,c,minc,zone)
    local g=Duel.GetTributeGroup(c):Filter(s.ntmat,nil)
    local sg=Duel.SelectTribute(tp,c,1,1,g,tp,zone)
    c:SetMaterial(sg)
    Duel.Release(sg,REASON_SUMMON|REASON_MATERIAL)
end
function s.spfilter(c,e,tp)
    return c:IsLevel(8) and c:IsRace(RACE_GALAXY)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.relfilter(c,e,tp,hasgy)
    if not c:IsRace(RACE_GALAXY) or not c:IsReleasable()
        or Duel.GetMZoneCount(tp,c)<=0 then return false end
    -- If a Level 8 Galaxy is already in the GY, any legal Galaxy tribute works.
    -- Otherwise, allow an eligible Main Deck Level 8 Galaxy to be tributed
    -- and subsequently revived (provided it actually reaches the GY).
    return hasgy or (c:IsLevel(8) and not c:IsType(TYPE_TOKEN|TYPE_FUSION|TYPE_RITUAL|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK)
        and c:IsAbleToGrave())
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    local hasgy=Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp)
    local g=Duel.GetMatchingGroup(s.relfilter,tp,LOCATION_MZONE,0,nil,e,tp,hasgy)
    if chk==0 then return #g>0 end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
    local sg=g:Select(tp,1,1,nil)
    Duel.Release(sg,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    -- Cost already validates the post-tribute zone and revival availability.
    -- Do NOT require an empty Monster Zone before paying that cost.
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
    if Duel.SetPossibleOperationInfo then
        Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
    end
end
function s.fusfilter(c)
    return c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_GALAXY)
end
function s.matfilter(c)
    return c:IsLocation(LOCATION_HAND|LOCATION_MZONE) and c:IsAbleToGrave()
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    -- The Tribute has already freed a zone. Check current space only now.
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,nil,e,tp)
    if #g==0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local tc=g:Select(tp,1,1,nil):GetFirst()
    if not tc or Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
    -- Diabolos must be one of the Fusion Materials, not merely on the field.
    if not c:IsRelateToEffect(e) or not c:IsFaceup() or not c:IsControler(tp) then return end
    local params={fusfilter=s.fusfilter,matfilter=s.matfilter,gc=c}
    local ftg=Fusion.SummonEffTG(params)
    local fop=Fusion.SummonEffOP(params)
    if ftg(e,tp,eg,ep,ev,re,r,rp,0) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
        Duel.BreakEffect()
        fop(e,tp,eg,ep,ev,re,r,rp)
    end
end
