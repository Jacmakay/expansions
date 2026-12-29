--Maximum Acceleration
local s,id=GetID()
function s.initial_effect(c)
 local e=Fusion.CreateSummonEff(c,aux.FilterBoolFunction(Card.IsRace,RACE_MACHINE),nil,nil,nil,nil,s.after)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCost(s.cost)
 c:RegisterEffect(e)
end
function s.payable(c)
 return c:IsMonster() and c:IsRace(RACE_MACHINE) and c:IsAbleToDeckAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.payable,tp,LOCATION_GRAVE,0,2,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.payable,tp,LOCATION_GRAVE,0,2,2,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.after(e,tc,tp,mat,stage)
 if stage==1 and tc:IsSummonType(SUMMON_TYPE_FUSION) and mat:IsExists(Card.IsType,1,nil,TYPE_MAXIMUM) then
  Duel.BreakEffect()
  Duel.Draw(tp,2,REASON_EFFECT)
 end
end
