local s,id=GetID()
function s.initial_effect(c)
 if 190019680~=0 then local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_CHANGE_CODE) a:SetProperty(EFFECT_FLAG_SINGLE_RANGE) a:SetRange(LOCATION_MZONE) a:SetValue(190019680) c:RegisterEffect(a) end
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1) e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)

end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return (true) and Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end Duel.DiscardDeck(tp,2,REASON_COST) end
function s.af(c) return (c:IsCode(190019681,190019682,190019683)) and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.af,tp,LOCATION_GRAVE,0,1,nil) end end
function s.op(e,tp) s.add(tp,s.af) end

function s.add(tp,f) local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil) if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) return true end return false end
