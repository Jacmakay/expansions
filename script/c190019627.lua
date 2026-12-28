-- Dominusteer Rosepamela — Seraphim Xtrella (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,true,190019625,190019626)
 Fusion.AddUnionFusionProc(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_DECKDES|CATEGORY_TOHAND|CATEGORY_ATKCHANGE)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
end

function s.take(tp,filter)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local c=Duel.SelectMatchingCard(tp,filter,tp,LOCATION_GRAVE,0,1,1,nil):GetFirst()
 if not c or Duel.SendtoHand(c,nil,REASON_EFFECT)==0 or not c:IsLocation(LOCATION_HAND) then return false end
 Duel.ConfirmCards(1-tp,c)
 return true
end

function s.trap(c)
 return c:IsType(TYPE_TRAP)
end
function s.main(c)
 return not c:IsType(TYPE_FUSION|TYPE_RITUAL|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK)
end
function s.mix(g,e,tp)
 if not g:IsExists(s.trap,1,nil) then return false end
 if not tp then return true end
 local need=3-Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)
 return need<=0 or g:IsExists(s.main,need,nil)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(Card.IsAbleToDeckOrExtraAsCost,tp,LOCATION_GRAVE,0,nil)
 if chk==0 then return #g>=3 and s.mix(g,e,tp) end
 local sg=aux.SelectUnselectGroup(g,e,tp,3,3,s.mix,1,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.recover(c)
 return s.trap(c) and c:IsAbleToHand()
end
function s.enemy(c)
 return c:IsFaceup() and c:IsNotMaximumModeSide()
end
function s.operation(e,tp)
 local c=e:GetHandler()
 if Duel.DiscardDeck(tp,3,REASON_EFFECT)<3 then return end
 if c:IsFaceup() and c:IsRelateToEffect(e) then
  local n=Effect.CreateEffect(c)
  n:SetType(EFFECT_TYPE_SINGLE)
  n:SetCode(EFFECT_CHANGE_CODE)
  n:SetValue(190019625)
  n:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
  c:RegisterEffect(n)
  local loss=math.max(0,c:GetDefense())
  for tc in Duel.GetMatchingGroup(s.enemy,tp,0,LOCATION_MZONE,nil):Iter() do
   local x=Effect.CreateEffect(c)
   x:SetType(EFFECT_TYPE_SINGLE)
   x:SetCode(EFFECT_UPDATE_ATTACK)
   x:SetValue(-loss)
   x:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,2)
   tc:RegisterEffect(x)
  end
 end
 if Duel.IsExistingMatchingCard(s.recover,tp,LOCATION_GRAVE,0,1,nil) then
  Duel.BreakEffect()
  s.take(tp,s.recover)
 end
end
