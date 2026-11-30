-- Hōgyoku of Terminus
-- Custom Rush Duel | 190019164
local s,id=GetID()
local AIZEN=190019156
local SPIRIT_RACE=0x100000000 -- Spirit race used by the Otherworldly Pack CDB
s.listed_names={AIZEN}

function s.initial_effect(c)
    -- [REQUIREMENT] Shuffle 2 Spells from the GY into the Deck.
    -- [EFFECT] Revive Aizen, then optionally Fusion Summon a Spirit.
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCountLimit(1)
    e1:SetCost(s.cost)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end

function s.costfilter(c)
    return c:IsType(TYPE_SPELL) and c:IsAbleToDeckAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE,0,2,nil)
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_GRAVE,0,2,2,nil)
    Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.revivefilter(c,e,tp)
    return c:IsCode(AIZEN) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsExistingMatchingCard(s.revivefilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end

-- Explicit named Fusion IDs remain valid on builds which do not expose RACE_SPIRIT.
function s.fusionfilter(c)
    if not c:IsType(TYPE_FUSION) then return false end
    return c:IsCode(190019158,190019161)
        or c:IsRace(SPIRIT_RACE)
        or (type(RACE_SPIRIT)=="number" and c:IsRace(RACE_SPIRIT))
end
function s.materialfilter(c)
    return c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:IsAbleToGrave()
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.revivefilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
    if #g~=1 then return end
    if Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)==0 then return end

    -- Check eligibility only AFTER Aizen is on the field. The built-in
    -- Fusion procedure handles material recipes, freed zones and proper summons.
    local check=Fusion.SummonEffTG(s.fusionfilter,s.materialfilter)
    if not check(e,tp,eg,ep,ev,re,r,rp,0) then return end
    if not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
    Duel.BreakEffect()
    local summon=Fusion.SummonEffOP(s.fusionfilter,s.materialfilter)
    summon(e,tp,eg,ep,ev,re,r,rp)
end
