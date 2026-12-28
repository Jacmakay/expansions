-- OuTerverSe O.T.E.S. — The Unwritten Eyes (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)

 local n=Effect.CreateEffect(c)
 n:SetType(EFFECT_TYPE_SINGLE)
 n:SetCode(EFFECT_CHANGE_CODE)
 n:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 n:SetRange(LOCATION_GRAVE)
 n:SetValue(160022200)
 c:RegisterEffect(n)

 local sp=Effect.CreateEffect(c)
 sp:SetType(EFFECT_TYPE_FIELD)
 sp:SetCode(EFFECT_SPSUMMON_PROC)
 sp:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 sp:SetRange(LOCATION_HAND)
 sp:SetCondition(s.spcon)
 sp:SetOperation(s.spop)
 c:RegisterEffect(sp)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TODECK)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
end

function s.payable(c)
 return c:IsAbleToDeckOrExtraAsCost() and c:IsMonster() and c:IsCode(160022200)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.payable,tp,LOCATION_GRAVE,0,nil)
 local check=nil
 if chk==0 then return aux.SelectUnselectGroup(g,e,tp,2,2,check,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,2,2,check,1,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.temp(c,src,code,v,n)
 local x=Effect.CreateEffect(src)
 x:SetType(EFFECT_TYPE_SINGLE)
 x:SetCode(code)
 x:SetValue(v)
 x:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,n)
 c:RegisterEffect(x)
end

function s.finish(e,tp,sc,materials,kind,reason)
 if not materials or #materials==0 then return end
 sc:SetMaterial(materials)
 local all=materials:AddMaximumCheck()
 if Duel.SendtoDeck(all,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|reason)~=#all then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(sc,kind,tp,tp,false,false,POS_FACEUP_ATTACK)>0 then sc:CompleteProcedure() end
end

function s.origin(c,tp)
 return c:IsFaceup() and c:IsCode(190019195) and c:IsAbleToGraveAsCost() and Duel.GetMZoneCount(tp,c)>0
end
function s.spcon(e,c)
 if not c then return true end
 local tp=c:GetControler()
 return Duel.IsExistingMatchingCard(s.origin,tp,LOCATION_MZONE,0,1,nil,tp)
end
function s.spop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.origin,tp,LOCATION_MZONE,0,1,1,nil,tp)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.mat(c,e)
 return c:IsMonster() and c:IsNotMaximumModeSide() and c:IsAbleToDeck() and not c:IsImmuneToEffect(e)
end
function s.fusion(c,e,tp,g)
 return c:IsType(TYPE_FUSION) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false,POS_FACEUP_ATTACK)
  and c:CheckFusionMaterial(g,nil,tp)
end
function s.ritmat(c,rc,tp)
 return c:GetLevel()>0 and c:IsCanBeRitualMaterial(rc,tp)
end
function s.first(c,g,lv,tp)
 if not c:IsLocation(LOCATION_MZONE) or Duel.GetMZoneCount(tp,c)<1 then return false end
 Duel.SetSelectedCard(c)
 return g:CheckWithSumGreater(Card.GetLevel,lv)
end
function s.ritual(c,e,tp,g)
 if not c:IsType(TYPE_RITUAL) or not c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,false,POS_FACEUP_ATTACK) then return false end
 local pool=g:Filter(s.ritmat,nil,c,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<1 then return pool:IsExists(s.first,1,nil,pool,c:GetLevel(),tp) end
 return pool:CheckWithSumGreater(Card.GetLevel,c:GetLevel())
end
function s.operation(e,tp)
 local c=e:GetHandler()
 if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
 s.temp(c,c,EFFECT_CHANGE_RACE,RACE_GALAXY,1)
 if not c:IsRace(RACE_GALAXY) then return end
 Duel.BreakEffect()
 local g=Duel.GetMatchingGroup(s.mat,tp,LOCATION_MZONE|LOCATION_GRAVE,LOCATION_GRAVE,nil,e)
 local fg=Duel.GetMatchingGroup(s.fusion,tp,LOCATION_EXTRA,0,nil,e,tp,g)
 local rg=Duel.GetMatchingGroup(s.ritual,tp,LOCATION_EXTRA,0,nil,e,tp,g)
 if #fg+#rg==0 then return end
 local op=Duel.SelectEffect(tp,{#fg>0,aux.Stringid(id,0)},{#rg>0,aux.Stringid(id,1)})
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 if op==1 then
  local fc=fg:Select(tp,1,1,nil):GetFirst()
  local mg=Duel.SelectFusionMaterial(tp,fc,g,nil,tp)
  s.finish(e,tp,fc,mg,SUMMON_TYPE_FUSION,REASON_FUSION)
 else
  local rc=rg:Select(tp,1,1,nil):GetFirst()
  local pool=g:Filter(s.ritmat,nil,rc,tp)
  local first
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<1 then
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
   first=pool:FilterSelect(tp,s.first,1,1,nil,pool,rc:GetLevel(),tp):GetFirst()
   pool:RemoveCard(first)
   Duel.SetSelectedCard(first)
  end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
  local mg=pool:SelectWithSumGreater(tp,Card.GetLevel,rc:GetLevel())
  if first then mg:AddCard(first) end
  s.finish(e,tp,rc,mg,SUMMON_TYPE_RITUAL,REASON_RITUAL)
 end
end
