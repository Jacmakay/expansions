-- Transam Diskarma Linac (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()
    local e=Effect.CreateEffect(c)
    e:SetDescription(aux.Stringid(id,0))
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetCategory(CATEGORY_ATKCHANGE)
    e:SetRange(LOCATION_MZONE)
    e:SetCountLimit(1,id)
    e:SetCondition(s.condition)
    e:SetCost(s.cost)
    e:SetTarget(s.target)
    e:SetOperation(s.operation)
    c:RegisterEffect(e)
end
function s.condition(e,tp)
    local c=e:GetHandler()
    return Duel.GetTurnPlayer()==tp and c:IsSummonPlayer(tp)
        and c:IsSummonType(SUMMON_TYPE_RITUAL) and c:IsStatus(STATUS_SPSUMMON_TURN)
        and c:GetMaterialCount()>0
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,1) end
    Duel.DiscardDeck(tp,1,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
    e:SetLabel(e:GetHandler():GetMaterialCount())
end
function s.operation(e,tp)
    local c=e:GetHandler()
    local ct=e:GetLabel()
    local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
    if ct<1 or #g==0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
    local chosen=g:Select(tp,1,math.min(ct,#g),nil)
    Duel.HintSelection(chosen)
    for tc in chosen:Iter() do
        local atk=Effect.CreateEffect(c)
        atk:SetType(EFFECT_TYPE_SINGLE)
        atk:SetCode(EFFECT_UPDATE_ATTACK)
        atk:SetValue(-1000)
        atk:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
        tc:RegisterEffect(atk)
    end
    -- One normal attack is already available. Only bonus attacks target monsters.
    if ct>1 and c:IsFaceup() and c:IsRelateToEffect(e) then
        local ex=Effect.CreateEffect(c)
        ex:SetType(EFFECT_TYPE_SINGLE)
        ex:SetCode(EFFECT_EXTRA_ATTACK_MONSTER)
        ex:SetValue(ct-1)
        ex:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
        c:RegisterEffect(ex)
    end
end
