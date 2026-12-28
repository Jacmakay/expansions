local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.costfilter(c) return c:IsMonster() and c:IsLevel(10) and c:IsAbleToGraveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND,0,1,nil) end
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND,0,1,1,nil),REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
end
function s.mat(c) return c:IsMonster() and c:IsAbleToGrave() end
function s.op(e,tp)
 if Duel.Draw(tp,1,REASON_EFFECT)==0 then return end
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() or not c:IsAbleToGrave() then return end
 local f=Duel.GetFirstMatchingCard(function(x) return x:IsCode(190019289) and x:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) end,tp,LOCATION_EXTRA,0,nil)
 if not f then return end
 local g=Duel.SelectMatchingCard(tp,s.mat,tp,LOCATION_HAND|LOCATION_MZONE,0,1,1,c)
 if #g==0 then return end
 g:AddCard(c)
 f:SetMaterial(g)
 Duel.BreakEffect()
 if Duel.SendtoGrave(g,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)==2 and Duel.GetLocationCountFromEx(tp,tp,nil,f)>0 then
  if Duel.SpecialSummon(f,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then f:CompleteProcedure() end
 end
end
