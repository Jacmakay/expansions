-- Encounter: Harbinger of Frost
-- Custom EDOPro Rush Duel Normal Spell (190019221)
-- [Requirement] Send 2 monsters from your hand and/or field to the GY.
-- [Effect] Special Summon 1 monster from your GY whose ATK does not exceed
-- the combined ATK of the monsters sent. If it is WATER or DARK, destroy
-- 1 card in your opponent's Spell & Trap Zone (if possible).
local s,id=GetID()

function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_TOGRAVE|CATEGORY_SPECIAL_SUMMON|CATEGORY_DESTROY)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetDescription(aux.Stringid(id,9))
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCost(s.cost)
    e1:SetTarget(s.target)
    e1:SetOperation(s.activate)
    c:RegisterEffect(e1)
end

-- Monsters must really be sendable to the GY as a requirement/cost.
function s.costfilter(c)
    return c:IsMonster() and c:IsAbleToGraveAsCost()
end

-- Use on-field ATK for face-up monsters, and printed ATK for cards in
-- the hand or face-down on the field. A ? ATK is treated as 0.
function s.sentatk(c)
    local atk
    if c:IsLocation(LOCATION_MZONE) and c:IsFaceup() then
        atk=c:GetAttack()
    else
        atk=c:GetTextAttack()
    end
    return math.max(0,atk)
end

function s.spfilter(c,e,tp,atk)
    return c:IsMonster() and c:GetAttack()<=atk
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

-- This checks monsters that would enter the GY after paying the cost.
-- It allows the Spell to revive a monster just sent as its requirement.
function s.sentspfilter(c,e,tp,atk)
    return s.sentatk(c)<=atk
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

-- Check a proposed two-monster payment before allowing it to be chosen.
function s.paircheck(sg,e,tp,mg)
    if #sg~=2 then return false end
    local sent_from_field=sg:FilterCount(Card.IsLocation,nil,LOCATION_MZONE)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)+sent_from_field<=0 then
        return false
    end
    local total=sg:GetSum(s.sentatk)
    return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),
            tp,LOCATION_GRAVE,0,1,nil,e,tp,total)
        or sg:IsExists(s.sentspfilter,1,nil,e,tp,total)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    local mg=Duel.GetMatchingGroup(s.costfilter,tp,LOCATION_HAND|LOCATION_MZONE,0,nil)
    if chk==0 then
        return #mg>=2 and aux.SelectUnselectGroup(mg,e,tp,2,2,s.paircheck,0)
    end
    local sg=aux.SelectUnselectGroup(mg,e,tp,2,2,s.paircheck,1,tp,HINTMSG_TOGRAVE)
    if not sg or #sg~=2 then return end
    local total=sg:GetSum(s.sentatk)
    e:SetLabel(total)
    Duel.SendtoGrave(sg,REASON_COST)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsPlayerCanSpecialSummon(tp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
    Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_SZONE)
end

function s.destroyfilter(c)
    return c:IsDestructable()
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
    local total=e:GetLabel()
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    if not Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),
        tp,LOCATION_GRAVE,0,1,nil,e,tp,total) then return end

    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),
        tp,LOCATION_GRAVE,0,1,1,nil,e,tp,total)
    local tc=sg:GetFirst()
    if not tc then return end
    if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end

    -- The bonus destruction is mandatory when there is a destroyable card.
    if tc:IsAttribute(ATTRIBUTE_WATER|ATTRIBUTE_DARK)
        and Duel.IsExistingMatchingCard(s.destroyfilter,tp,0,LOCATION_SZONE,1,nil) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
        local dg=Duel.SelectMatchingCard(tp,s.destroyfilter,tp,0,LOCATION_SZONE,1,1,nil)
        if #dg>0 then Duel.Destroy(dg,REASON_EFFECT) end
    end
end
