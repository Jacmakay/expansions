-- Vergil — The Doppelgänger
-- Custom Rush Duel | 190019184
local s,id=GetID()
function s.initial_effect(c)
    local es=Effect.CreateEffect(c)
    es:SetType(EFFECT_TYPE_FIELD)
    es:SetCode(EFFECT_SPSUMMON_PROC)
    es:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    es:SetRange(LOCATION_HAND)
    es:SetCondition(s.spcon)

    c:RegisterEffect(es)
    local ec=Effect.CreateEffect(c)
    ec:SetType(EFFECT_TYPE_SINGLE)
    ec:SetCode(EFFECT_CHANGE_CODE)
    ec:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    ec:SetRange(LOCATION_MZONE)
    ec:SetValue(190019180)
    c:RegisterEffect(ec)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetDescription(aux.Stringid(id,9))
    e:SetRange(LOCATION_MZONE)
    e:SetCountLimit(1)
    e:SetCategory(CATEGORY_TOHAND)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.spfilter(c) return c:IsFaceup() and c:IsCode(190019180) end
function s.spcon(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_MZONE,0,1,nil)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
    Duel.DiscardDeck(tp,2,REASON_COST)
end
function s.hf(c) return c:IsCode(190019214) and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.hf,tp,LOCATION_GRAVE,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,s.hf,tp,LOCATION_GRAVE,0,1,1,nil)
    if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
end
