-- The Shinigami From Afar — Moonlit Resolve
-- Custom Rush Duel | 190019120
local s,id=GetID()
function s.initial_effect(c)
    local ec=Effect.CreateEffect(c)
    ec:SetType(EFFECT_TYPE_SINGLE)
    ec:SetCode(EFFECT_CHANGE_CODE)
    ec:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    ec:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
    ec:SetValue(190019100)
    c:RegisterEffect(ec)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetDescription(aux.Stringid(id,9))
    e:SetRange(LOCATION_MZONE)
    e:SetCountLimit(1)
    e:SetCategory(CATEGORY_ATKCHANGE|CATEGORY_TOHAND)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
    Duel.DiscardDeck(tp,2,REASON_COST)
end
function s.atk(c,owner,n,final,lasting)
    if not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) then return end
    local e=Effect.CreateEffect(owner)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetCode(final and EFFECT_SET_ATTACK_FINAL or EFFECT_UPDATE_ATTACK)
    e:SetValue(n)
    e:SetReset(RESET_EVENT|RESETS_STANDARD|(lasting and 0 or RESET_PHASE|PHASE_END))
    c:RegisterEffect(e)
end
function s.hf(c) return c:IsCode(190019102,190019109) and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.hf,tp,LOCATION_GRAVE,0,1,nil) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then s.atk(c,c,500,false,false) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,s.hf,tp,LOCATION_GRAVE,0,1,1,nil)
    if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
end
