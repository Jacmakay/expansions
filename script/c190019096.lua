-- Dominus Emperor Form: Greater Titan
-- Custom EDOPro Rush Duel Ritual/Effect Monster
-- Card ID: 190019096
-- Ritual Spell: "I Will Rule" (190019097)

local s,id=GetID()

function s.initial_effect(c)
    -- Rush Ritual Monster: must be properly Ritual Summoned first.
    c:EnableReviveLimit()

    -- Remember that this card was Ritual Summoned this turn.
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
    e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
    e0:SetCode(EVENT_SPSUMMON_SUCCESS)
    e0:SetCondition(s.regcon)
    e0:SetOperation(s.regop)
    c:RegisterEffect(e0)

    -- [REQUIREMENT] On the turn this card was Ritual Summoned,
    -- send 1 card from your hand or field to the Graveyard.
    -- [EFFECT] Destroy all Defense Position monsters your opponent controls,
    -- then this card gains 1000 ATK.
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_DESTROY|CATEGORY_ATKCHANGE)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetDescription(aux.Stringid(id,9))
    e1:SetRange(LOCATION_MZONE)
    e1:SetCountLimit(1)
    e1:SetCondition(s.condition)
    e1:SetCost(s.cost)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end

function s.regcon(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL)
end

function s.regop(e,tp,eg,ep,ev,re,r,rp)
    -- A flag on this copy of the card expires at the end of this turn.
    e:GetHandler():RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
end

function s.condition(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetTurnPlayer()==tp and e:GetHandler():GetFlagEffect(id)>0
end

-- Any card in your hand or on your field that can be sent as the requirement.
function s.costfilter(c)
    return c:IsAbleToGraveAsCost()
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,nil)
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,1,nil)
    Duel.SendtoGrave(g,REASON_COST)
end

function s.defensefilter(c)
    return c:IsDefensePos()
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    local g=Duel.GetMatchingGroup(s.defensefilter,tp,0,LOCATION_MZONE,nil)
    if chk==0 then return #g>0 end
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,1-tp,LOCATION_MZONE)
end

function s.operation(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local g=Duel.GetMatchingGroup(s.defensefilter,tp,0,LOCATION_MZONE,nil)
    if #g==0 then return end
    if Duel.Destroy(g,REASON_EFFECT)==0 then return end

    -- The ATK increase is permanent while this copy remains on the field.
    if c:IsFaceup() and c:IsRelateToEffect(e) then
        local e1=Effect.CreateEffect(c)
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_UPDATE_ATTACK)
        e1:SetValue(1000)
        e1:SetReset(RESET_EVENT|RESETS_STANDARD)
        c:RegisterEffect(e1)
    end
end
