local s,id=GetID()
function s.initial_effect(c)
 Fusion.AddProcMix(c,true,true,190019670,s.lm,s.dg)
 c:EnableReviveLimit()
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1) e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)
end
function s.cf(c) return c:IsRace(RACE_MACHINE|RACE_GALAXY) and c:IsAbleToDeckOrExtraAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,3,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,3,3,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.lm(c) return c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_LIGHT) end
function s.dg(c,fc,st,tp)
 if fc then return c:IsRace(RACE_GALAXY,fc,st,tp) and c:IsAttribute(ATTRIBUTE_DARK,fc,st,tp) end
 return c:IsRace(RACE_GALAXY) and c:IsAttribute(ATTRIBUTE_DARK)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=3 end end
function s.op(e,tp)
 local c=e:GetHandler() Duel.DiscardDeck(tp,3,REASON_EFFECT)
 local g=Duel.GetOperatedGroup():Filter(function(x) return x:IsLocation(LOCATION_GRAVE) and (s.lm(x) or s.dg(x)) end,nil)
 if not c:IsRelateToEffect(e) then return end
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_PIERCE) a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(a)
 if #g>0 then local b=a:Clone() b:SetCode(EFFECT_EXTRA_ATTACK_MONSTER) b:SetValue(#g) c:RegisterEffect(b) end
end
