-- The Singularity of Souls Golem Sage
local s,id=GetID()
function s.initial_effect(c)

 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(Card.IsAbleToDeckAsCost,tp,LOCATION_GRAVE,0,nil)
 local function valid(sg) return #sg==4 and s.available(e,tp,sg) end
 if chk==0 then
  return #g>=4 and s.available(e,tp,nil)
   and aux.SelectUnselectGroup(g,e,tp,4,4,valid,0)
 end
 local sg=aux.SelectUnselectGroup(g,e,tp,4,4,valid,1,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.high(c) return c:IsMonster() and c:IsLevelAbove(10) end
function s.available(e,tp,except)
 return Duel.IsExistingMatchingCard(s.high,tp,LOCATION_GRAVE,0,1,except)
end
function s.op(e,tp)
 local c=e:GetHandler()
 if not (c:IsFaceup() and c:IsRelateToEffect(e)) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
 local x=Duel.SelectMatchingCard(tp,s.high,tp,LOCATION_GRAVE,0,1,1,nil):GetFirst()
 if not x then return end
 local code=x:GetCode()
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE)
 a:SetCode(EFFECT_CHANGE_CODE)
 a:SetValue(code)
 a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(a)
 local b=a:Clone()
 b:SetCode(EFFECT_UPDATE_LEVEL)
 b:SetValue(6)
 c:RegisterEffect(b)
 if not x:IsType(TYPE_FUSION|TYPE_RITUAL|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK)
  and x:IsAbleToHand() and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  Duel.BreakEffect()
  if Duel.SendtoHand(x,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,x) end
 end
end
