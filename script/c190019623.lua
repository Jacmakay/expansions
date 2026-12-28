-- Encounter: Under pressure By Espada 4 (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCategory(CATEGORY_TOHAND|CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON|CATEGORY_ATKCHANGE)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.available(e,tp) end
end

function s.finish(e,tp,sc,materials,kind,reason)
 if not materials or #materials==0 then return end
 sc:SetMaterial(materials)
 local all=materials:AddMaximumCheck()
 if Duel.SendtoDeck(all,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|reason)~=#all then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(sc,kind,tp,tp,false,false,POS_FACEUP_ATTACK)>0 then sc:CompleteProcedure() end
end

function s.temp(c,src,code,v,n)
 local x=Effect.CreateEffect(src)
 x:SetType(EFFECT_TYPE_SINGLE)
 x:SetCode(code)
 x:SetValue(v)
 x:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,n)
 c:RegisterEffect(x)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeckAsCost,tp,LOCATION_HAND,0,1,c) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeckAsCost,tp,LOCATION_HAND,0,1,1,c)
 Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_COST)
end
function s.stat(c)
 return c:IsMonster() and c:IsRace(RACE_GALAXY) and (c:GetAttack()==900 or c:GetDefense()==2600)
end
function s.jest(c)
 return c:IsCode(160017058) and c:IsAbleToHand()
end
function s.pick(c,tp)
 return s.stat(c) and c:IsAbleToHand() and Duel.IsExistingMatchingCard(s.jest,tp,LOCATION_GRAVE,0,1,c)
end
function s.boost(c)
 return c:IsFaceup() and c:IsNotMaximumModeSide() and s.stat(c)
end
function s.mat(c,e,fc)
 return c:IsMonster() and c:IsNotMaximumModeSide() and c:IsAbleToDeck() and not c:IsImmuneToEffect(e)
  and (c:IsCode(160302001) or c:IsRace(RACE_GALAXY)) and c:IsCanBeFusionMaterial(fc)
end
function s.pair(g,e,tp)
 -- Dragias + Galaxy, or two distinct Galaxies with one standing in for Dragias.
 return #g==2 and g:IsExists(Card.IsRace,1,nil,RACE_GALAXY) and Duel.GetMZoneCount(tp,g)>0
end
function s.materials(e,tp,fc)
 return Duel.GetMatchingGroup(s.mat,tp,LOCATION_MZONE|LOCATION_GRAVE,0,nil,e,fc)
end
function s.lugh(c,e,tp)
 return c:IsCode(190019319) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false,POS_FACEUP_ATTACK)
  and aux.SelectUnselectGroup(s.materials(e,tp,c),e,tp,2,2,s.pair,0)
end
function s.choices(e,tp)
 return Duel.IsExistingMatchingCard(s.pick,tp,LOCATION_GRAVE,0,1,nil,tp),
  Duel.IsExistingMatchingCard(s.lugh,tp,LOCATION_EXTRA,0,1,nil,e,tp),
  Duel.IsExistingMatchingCard(s.boost,tp,LOCATION_MZONE,0,1,nil)
end
function s.available(e,tp)
 local a,b,c=s.choices(e,tp)
 return a or b or c
end
function s.operation(e,tp)
 local a,b,c=s.choices(e,tp)
 if not (a or b or c) then return end
 local op=Duel.SelectEffect(tp,{a,aux.Stringid(id,0)},{b,aux.Stringid(id,1)},{c,aux.Stringid(id,2)})
 if op==1 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,s.pick,tp,LOCATION_GRAVE,0,1,1,nil,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local h=Duel.SelectMatchingCard(tp,s.jest,tp,LOCATION_GRAVE,0,1,1,g)
  g:Merge(h)
  if #g==2 then
   Duel.SendtoHand(g,nil,REASON_EFFECT)
   Duel.ConfirmCards(1-tp,g:Filter(Card.IsLocation,nil,LOCATION_HAND))
  end
 elseif op==2 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local fc=Duel.SelectMatchingCard(tp,s.lugh,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()
  local mg=aux.SelectUnselectGroup(s.materials(e,tp,fc),e,tp,2,2,s.pair,1,tp,HINTMSG_FMATERIAL)
  s.finish(e,tp,fc,mg,SUMMON_TYPE_FUSION,REASON_FUSION)
 else
  for tc in Duel.GetMatchingGroup(s.boost,tp,LOCATION_MZONE,0,nil):Iter() do
   s.temp(tc,e:GetHandler(),EFFECT_UPDATE_ATTACK,2000,2)
  end
 end
end
