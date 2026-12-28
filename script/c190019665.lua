local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetCode(EFFECT_SPSUMMON_PROC)
 e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e:SetRange(LOCATION_HAND)
 e:SetCondition(s.sc)
 e:SetOperation(s.so)
 c:RegisterEffect(e)
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_IGNITION)
 a:SetDescription(aux.Stringid(id,9))
 a:SetRange(LOCATION_MZONE)
 a:SetCountLimit(1,id)
 a:SetCost(s.cost)
 a:SetTarget(s.tg)
 a:SetOperation(s.op)
 c:RegisterEffect(a)
end
function s.recent(c)
 return c:IsFaceup() and c:IsSummonType(SUMMON_TYPE_SPECIAL) and c:GetTurnID()==Duel.GetTurnCount()
end
function s.sf(c)
 return c:IsMonster() and (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and c:IsAbleToGraveAsCost() and (c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_LIGHT))
end
function s.sc(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 return Duel.IsExistingMatchingCard(function(x) return s.sf(x) and (Duel.GetLocationCount(tp,LOCATION_MZONE)>0 or x:IsLocation(LOCATION_MZONE)) end,tp,LOCATION_HAND|LOCATION_MZONE,0,1,c)
end
function s.so(e,tp,eg,ep,ev,re,r,rp,c)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,function(x) return s.sf(x) and (Duel.GetLocationCount(tp,LOCATION_MZONE)>0 or x:IsLocation(LOCATION_MZONE)) end,tp,LOCATION_HAND|LOCATION_MZONE,0,1,1,c)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end
function s.f(c,e,tp) return c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsType(TYPE_RITUAL) and c:IsAbleToDeck() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.f,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.f,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 if #g==0 then return end
 if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 and s.recent(c) and Duel.IsExistingMatchingCard(s.add,tp,LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
 local h=Duel.SelectMatchingCard(tp,s.add,tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.SendtoHand(h,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,h)
 end
end
function s.add(c) return c:IsRace(RACE_MACHINE) and c:IsLevel(1) and c:IsAbleToHand() end
