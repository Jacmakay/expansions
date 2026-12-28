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
 a:SetCountLimit(1)
 a:SetCost(s.cost)
 a:SetTarget(s.tg)
 a:SetOperation(s.op)
 c:RegisterEffect(a)
end
function s.recent(c)
 return c:IsFaceup() and c:IsSummonType(SUMMON_TYPE_SPECIAL) and c:GetTurnID()==Duel.GetTurnCount()
end
function s.sf(c)
 return c:IsMonster() and (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and c:IsAbleToGraveAsCost() and ((c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_LIGHT)) or (c:IsRace(RACE_ROCK) and c:IsAttribute(ATTRIBUTE_EARTH)))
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
function s.f(c,e,tp) return ((c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_LIGHT)) and c:IsLevel(1) or (c:IsRace(RACE_ROCK) and c:IsAttribute(ATTRIBUTE_EARTH)) and c:IsLevelBelow(4)) and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.f,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.f,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 if #g==0 then return end
 if Duel.SendtoHand(g,nil,REASON_EFFECT)==0 then return end
 Duel.ConfirmCards(1-tp,g)
 if c:IsFaceup() and c:IsRelateToEffect(e) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_CHANGE_CODE) a:SetValue(g:GetFirst():GetCode()) a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(a)
 end
 if s.recent(c) and s.fc(e,tp) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then s.fusion(e,tp) end
end

function s.fpool(e,tp)
 local mg=Duel.GetMatchingGroup(function(tc)
  return tc:IsMonster() and tc:IsAbleToDeck() and not tc:IsImmuneToEffect(e)
   and (tc:IsLocation(LOCATION_GRAVE) or (tc:IsFaceup() and tc:IsNotMaximumModeSide()))
 end,tp,LOCATION_GRAVE|LOCATION_MZONE,0,nil)
 local fg=Duel.GetMatchingGroup(function(fc)
  return fc:IsType(TYPE_FUSION) and fc:IsRace(RACE_MACHINE|RACE_ROCK)
   and fc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false,POS_FACEUP)
   and fc:CheckFusionMaterial(mg,nil,tp)
 end,tp,LOCATION_EXTRA,0,nil)
 return fg,mg
end
function s.fc(e,tp)
 local fg=s.fpool(e,tp)
 return #fg>0
end
function s.fusion(e,tp)
 local fg,mg=s.fpool(e,tp)
 if #fg==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local fc=fg:Select(tp,1,1,nil):GetFirst()
 local sg=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp)
 if not sg or #sg==0 then return end
 fc:SetMaterial(sg)
 if Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)~=#sg then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then fc:CompleteProcedure() end
end
