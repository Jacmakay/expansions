-- Handy Lady — Ryu Force Ascendant (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)
 local n=Effect.CreateEffect(c)
 n:SetType(EFFECT_TYPE_SINGLE)
 n:SetCode(EFFECT_CHANGE_CODE)
 n:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 n:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
 n:SetValue(160006013)
 c:RegisterEffect(n)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON|CATEGORY_TOHAND)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.can(e,tp,s.revive) or #s.pool(e,tp)>0 or Duel.IsExistingMatchingCard(s.spell,tp,LOCATION_GRAVE,0,1,nil) end
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end

function s.can(e,tp,f)
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(f,tp,LOCATION_GRAVE,0,1,nil,e,tp)
end
function s.summon(e,tp,f)
 if not s.can(e,tp,f) then return false end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 return #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0
end

function s.take(tp,filter)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local c=Duel.SelectMatchingCard(tp,filter,tp,LOCATION_GRAVE,0,1,1,nil):GetFirst()
 if not c or Duel.SendtoHand(c,nil,REASON_EFFECT)==0 or not c:IsLocation(LOCATION_HAND) then return false end
 Duel.ConfirmCards(1-tp,c)
 return true
end
function s.temp(c,src,code,v,n)
 local x=Effect.CreateEffect(src)
 x:SetType(EFFECT_TYPE_SINGLE)
 x:SetCode(code)
 x:SetValue(v)
 x:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,n)
 c:RegisterEffect(x)
end

function s.mat(c,e)
 return c:IsMonster() and c:IsNotMaximumModeSide() and c:IsAbleToDeck() and not c:IsImmuneToEffect(e)
end

function s.fc(c,e,tp,g)
 return c:IsType(TYPE_FUSION) and c:IsAttribute(ATTRIBUTE_WIND) and c:IsRace(RACE_PSYCHIC)
  and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false,POS_FACEUP_ATTACK)
  and c:CheckFusionMaterial(g,nil,tp)
end
function s.pool(e,tp)
 local mg=Duel.GetMatchingGroup(s.mat,tp,LOCATION_MZONE|LOCATION_GRAVE,0,nil,e)
 local fg=Duel.GetMatchingGroup(s.fc,tp,LOCATION_EXTRA,0,nil,e,tp,mg)
 return fg,mg
end
function s.fuse(e,tp)
 local fg,mg=s.pool(e,tp)
 if #fg==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local fc=fg:Select(tp,1,1,nil):GetFirst()
 local sg=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp)
 if not sg or #sg==0 then return end
 local hand=sg:Filter(Card.IsLocation,nil,LOCATION_HAND)
 if #hand>0 then Duel.ConfirmCards(1-tp,hand) end
 fc:SetMaterial(sg)
 local all=sg:AddMaximumCheck()
 if Duel.SendtoDeck(all,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)~=#all then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP_ATTACK)>0 then fc:CompleteProcedure() end
end

function s.revive(c,e,tp)
 return c:IsAttribute(ATTRIBUTE_WIND) and c:GetDefense()==1200 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.spell(c)
 return c:IsCode(190019301) and c:IsAbleToHand()
end
function s.operation(e,tp)
 local a=s.can(e,tp,s.revive)
 local b=#s.pool(e,tp)>0
 local d=Duel.IsExistingMatchingCard(s.spell,tp,LOCATION_GRAVE,0,1,nil)
 if not (a or b or d) then return end
 local op=Duel.SelectEffect(tp,{a,aux.Stringid(id,0)},{b,aux.Stringid(id,1)},{d,aux.Stringid(id,2)})
 if op==1 then s.summon(e,tp,s.revive)
 elseif op==2 then s.fuse(e,tp)
 elseif op==3 and s.take(tp,s.spell) then
  local c=e:GetHandler()
  if c:IsFaceup() and c:IsRelateToEffect(e) then
   Duel.BreakEffect()
   s.temp(c,c,EFFECT_UPDATE_LEVEL,6,1)
  end
 end
end
