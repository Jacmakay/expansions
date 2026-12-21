local s,id=GetID()
function s.trap(c) return c:IsType(TYPE_TRAP) and c:IsSSetable() end
function s.contact(g) Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL) end
function s.initial_effect(c)
c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,190019643,190019642)
 Fusion.AddContactProc(c,function(tp) return Duel.GetMatchingGroup(function(c) return c:IsFaceup() and c:IsAbleToDeckOrExtraAsCost() end,tp,LOCATION_MZONE,0,nil) end,s.contact,nil,nil,SUMMON_TYPE_FUSION,nil,false)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,nil) end
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,nil),REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
end
function s.operation(e,tp)
 local c=e:GetHandler()
 local tc=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil):GetFirst()
 if not tc then return end
 local atk=tc:GetAttack()
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_SET_ATTACK_FINAL) a:SetValue(math.floor(atk/2)) a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_OPPO_TURN) tc:RegisterEffect(a)
 local lost=math.max(0,atk-tc:GetAttack())
 if c:IsFaceup() and c:IsRelateToEffect(e) then local b=a:Clone() b:SetCode(EFFECT_UPDATE_ATTACK) b:SetValue(lost) c:RegisterEffect(b) end
 if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.trap,tp,LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
 local g=Duel.SelectMatchingCard(tp,s.trap,tp,LOCATION_GRAVE,0,1,1,nil) Duel.SSet(tp,g) end
end
