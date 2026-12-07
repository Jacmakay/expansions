--Hell God of the Underworld
--Creation Pack 3 Over Tempest | Rush Duel
local s,id=GetID()
local REQUIEM=160010025
local STRIKE=190019393
s.listed_names={REQUIEM,STRIKE}
function s.initial_effect(c)
    local n=Effect.CreateEffect(c)
    n:SetType(EFFECT_TYPE_SINGLE)
    n:SetCode(EFFECT_CHANGE_CODE)
    n:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    n:SetRange(LOCATION_MZONE)
    n:SetValue(REQUIEM)
    c:RegisterEffect(n)
    local e=Effect.CreateEffect(c)
    e:SetDescription(aux.Stringid(id,0))
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetRange(LOCATION_MZONE)
    e:SetCountLimit(1)
    e:SetCategory(CATEGORY_TOHAND)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
end
function s.recover(tp,filter,optional)
    if not Duel.IsExistingMatchingCard(filter,tp,LOCATION_GRAVE,0,1,nil) then return false end
    if optional and not Duel.SelectYesNo(tp,aux.Stringid(id,optional)) then return false end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,filter,tp,LOCATION_GRAVE,0,1,1,nil)
    if #g==0 then return false end
    local tc=g:GetFirst()
    Duel.SendtoHand(tc,nil,REASON_EFFECT)
    if tc:IsLocation(LOCATION_HAND) then Duel.ConfirmCards(1-tp,tc) return true end
    return false
end
function s.filter(c)
    return c:IsCode(STRIKE) and c:IsAbleToHand()
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_GRAVE,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    if Duel.DiscardDeck(tp,2,REASON_COST)~=2 then return end
    s.recover(tp,s.filter,nil)
end
