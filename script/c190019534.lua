local s,id=GetID()
function s.ign(c,cost,hard)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE)
 if hard then e:SetCountLimit(1,id) else e:SetCountLimit(1) end
 e:SetCost(cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e) return e
end
function s.mill(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end Duel.DiscardDeck(tp,2,REASON_COST)
end
function s.earth(c) return c:IsAttribute(ATTRIBUTE_EARTH) and c:IsRace(RACE_MACHINE) end
function s.equal(c) return c:GetBaseAttack()==c:GetBaseDefense() end
function s.rec(c) return s.earth(c) and c:IsAbleToDeckAsCost() end
function s.recycle(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rec,tp,LOCATION_GRAVE,0,2,nil) end
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.rec,tp,LOCATION_GRAVE,0,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.pay(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,e:GetHandler()) end
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,1,e:GetHandler()),REASON_COST)
end
function s.boost(c,n)
 for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE}) do local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(code) e:SetValue(n) e:SetReset(RESET_EVENT|RESETS_STANDARD) c:RegisterEffect(e) end
end
function s.add(tp,f,optional)
 if not Duel.IsExistingMatchingCard(f,tp,LOCATION_GRAVE,0,1,nil) then return end
 if optional and not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil) if Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.initial_effect(c)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(EFFECT_CHANGE_CODE) e:SetRange(LOCATION_MZONE) e:SetProperty(EFFECT_FLAG_SINGLE_RANGE) e:SetValue(190019064) c:RegisterEffect(e)
 s.ign(c,s.mill,true)
end
function s.posfilter(c)
 return c:IsFaceup() and c:IsAttackPos() and c:IsCanChangePosition()
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.posfilter,tp,0,LOCATION_MZONE,1,nil) end
end
function s.op(e,tp)
 local g=Duel.SelectMatchingCard(tp,s.posfilter,tp,0,LOCATION_MZONE,1,1,nil)
 if #g>0 and Duel.ChangePosition(g,POS_FACEUP_DEFENSE)>0 then
  s.add(tp,function(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_EARTH) and s.equal(c) and c:IsAbleToHand() end,true)
 end
end
