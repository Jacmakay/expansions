--I-A-G Delta Accelerator
local s,id=GetID()
function s.initial_effect(c)
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_FIELD)
 p:SetCode(EFFECT_SPSUMMON_PROC)
 p:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SPSUM_PARAM)
 p:SetRange(LOCATION_HAND)
 p:SetCondition(s.spcon)
 p:SetTargetRange(POS_FACEUP_DEFENSE,0)
 c:RegisterEffect(p)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.spcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsRace,RACE_MACHINE),tp,LOCATION_MZONE,0,1,nil)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end
function s.rec(c) return (c:IsType(TYPE_MAXIMUM) or c:IsType(TYPE_UNION) or c:IsCode(190019502)) and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rec,tp,LOCATION_GRAVE,0,1,nil) end
end
function s.op(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.rec,tp,LOCATION_GRAVE,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
end
