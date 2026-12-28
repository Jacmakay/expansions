-- Fear of the Unknown (190019433)
-- Normal Spell
-- [REQUIREMENT] Send 1 card from your hand to the GY.
-- [EFFECT] Set up to 2 face-up opposing monsters. If you control a face-up
-- Level 10+ DARK Spellcaster or Zombie, you may destroy 1 opposing Set card.
local s,id=GetID()
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_TOGRAVE|CATEGORY_POSITION|CATEGORY_DESTROY)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetDescription(aux.Stringid(id,9))
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCost(s.cost)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end
function s.hfilter(c) return c:IsAbleToGraveAsCost() end
function s.posfilter(c) return c:IsFaceup() and c:IsCanTurnSet() end
function s.bossfilter(c)
    return c:IsFaceup() and c:IsMonster() and c:IsLevelAbove(10)
        and c:IsAttribute(ATTRIBUTE_DARK)
        and (c:IsRace(RACE_SPELLCASTER) or c:IsRace(RACE_ZOMBIE))
end
function s.setfilter(c) return c:IsFacedown() and c:IsOnField() and c:IsDestructable() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.hfilter,tp,LOCATION_HAND,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g=Duel.SelectMatchingCard(tp,s.hfilter,tp,LOCATION_HAND,0,1,1,nil)
    if #g>0 then Duel.SendtoGrave(g,REASON_COST) end
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.posfilter,tp,0,LOCATION_MZONE,1,nil)
        or (Duel.IsExistingMatchingCard(s.bossfilter,tp,LOCATION_MZONE,0,1,nil)
            and Duel.IsExistingMatchingCard(s.setfilter,tp,0,LOCATION_ONFIELD,1,nil)) end
    Duel.SetPossibleOperationInfo(0,CATEGORY_POSITION,nil,2,1-tp,LOCATION_MZONE)
    Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(s.posfilter,tp,0,LOCATION_MZONE,nil)
    if #g>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
        local sg=g:Select(tp,0,math.min(2,#g))
        if #sg>0 then Duel.ChangePosition(sg,POS_FACEDOWN_DEFENSE) end
    end
    if Duel.IsExistingMatchingCard(s.bossfilter,tp,LOCATION_MZONE,0,1,nil)
        and Duel.IsExistingMatchingCard(s.setfilter,tp,0,LOCATION_ONFIELD,1,nil)
        and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
        local sg=Duel.SelectMatchingCard(tp,s.setfilter,tp,0,LOCATION_ONFIELD,1,1,nil)
        if #sg>0 then Duel.Destroy(sg,REASON_EFFECT) end
    end
end
