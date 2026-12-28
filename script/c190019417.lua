-- Infinity Karma (190019417)
-- Normal Spell
-- [REQUIREMENT] Send 1 Fiend from your hand to GY.
-- [EFFECT] Up to 2 face-up Fiends you control each gain 1000 ATK until EOT.
-- If "Crimson Nova Servitor of Infinity" is on your field, you can also
-- destroy 1 opponent's Spell/Trap Card.
local s,id=GetID()
local CRIMSON_NOVA=190019416
s.listed_names={CRIMSON_NOVA}
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_TOGRAVE|CATEGORY_ATKCHANGE|CATEGORY_DESTROY)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetDescription(aux.Stringid(id,9))
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCost(s.cost)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end
function s.handfilter(c) return c:IsMonster() and c:IsRace(RACE_FIEND) and c:IsAbleToGraveAsCost() end
function s.atkfilter(c) return c:IsFaceup() and c:IsMonster() and c:IsRace(RACE_FIEND) end
function s.novafilter(c) return c:IsFaceup() and c:IsCode(CRIMSON_NOVA) end
function s.stfilter(c) return c:IsSpellTrap() and c:IsDestructable() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.handfilter,tp,LOCATION_HAND,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g=Duel.SelectMatchingCard(tp,s.handfilter,tp,LOCATION_HAND,0,1,1,nil)
    if #g>0 then Duel.SendtoGrave(g,REASON_COST) end
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.atkfilter,tp,LOCATION_MZONE,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_ATKCHANGE,nil,2,tp,LOCATION_MZONE)
    Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_SZONE)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(s.atkfilter,tp,LOCATION_MZONE,0,nil)
    if #g>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
        local sg=g:Select(tp,1,math.min(2,#g))
        for tc in aux.Next(sg) do
            local e1=Effect.CreateEffect(e:GetHandler())
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_UPDATE_ATTACK)
            e1:SetValue(1000)
            e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
            tc:RegisterEffect(e1)
        end
    end
    if Duel.IsExistingMatchingCard(s.novafilter,tp,LOCATION_MZONE,0,1,nil)
        and Duel.IsExistingMatchingCard(s.stfilter,tp,0,LOCATION_SZONE,1,nil)
        and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
        local sg=Duel.SelectMatchingCard(tp,s.stfilter,tp,0,LOCATION_SZONE,1,1,nil)
        if #sg>0 then Duel.Destroy(sg,REASON_EFFECT) end
    end
end
