-- Toon Force | Rush Duel
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_COUNT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019661,slot))
 return e
end
local AWAKENING=190019660
local NOVA=190019663
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE) e:SetCode(EVENT_FREE_CHAIN)
 e:SetCountLimit(1,id) e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,e:GetHandler()) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,e:GetHandler()),REASON_COST)
end
function s.toon(c) return c:IsFaceup() and c:IsType(TYPE_TOON) end
function s.sf(c,e,tp)
 return (c:IsCode(AWAKENING) or (c:IsMonster() and c:IsType(TYPE_TOON))) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.options(e,tp)
 local opt={}
 if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.sf,tp,LOCATION_HAND|LOCATION_GRAVE,0,1,nil,e,tp) then opt[#opt+1]=0 end
 if Duel.IsExistingMatchingCard(s.toon,tp,LOCATION_MZONE,0,1,nil) then opt[#opt+1]=1 opt[#opt+1]=2 end
 if Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) then opt[#opt+1]=3 end
 return opt
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 local opt=s.options(e,tp)
 if chk==0 then return #opt>0 end
 local labels={}
 for i,o in ipairs(opt) do labels[i]=aux.Stringid(id,o) end
 e:SetLabel(opt[Duel.SelectOption(tp,table.unpack(labels))+1])
end
function s.temp(source,tc,code,value)
 local a=Effect.CreateEffect(source)
 a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(code) a:SetValue(value)
 a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,2)
 tc:RegisterEffect(packProtectionHint(a))
end
function s.mat(c,e)
 return c:IsMonster() and c:IsAbleToGrave() and (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and not c:IsImmuneToEffect(e)
end
function s.ritmat(c,e)
 return s.mat(c,e) and c:GetLevel()>0
end
function s.ritgoal(tp,g,rc,lv)
 return #g>0 and lv>=rc:GetLevel() and Duel.GetLocationCountFromEx(tp,tp,g,rc)>0
end
-- Select a material group with no unnecessary monsters (level sum can exceed the Ritual Level).
function s.ritsearch(tp,rc,cards,start,g,lv)
 if lv>=rc:GetLevel() then return s.ritgoal(tp,g,rc,lv) end
 for i=start,#cards do
  local c=cards[i]
  g:AddCard(c)
  local ok=s.ritsearch(tp,rc,cards,i+1,g,lv+c:GetLevel())
  g:RemoveCard(c)
  if ok then return true end
 end
 return false
end
function s.array(g)
 local t={}
 for c in aux.Next(g) do t[#t+1]=c end
 return t
end
function s.ritualcheck(c,e,tp,pool)
 return c:IsCode(NOVA) and c:IsType(TYPE_RITUAL) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,false)
  and s.ritsearch(tp,c,s.array(pool),1,Group.CreateGroup(),0)
end
function s.fusioncheck(c,e,tp,mg)
 return c:IsType(TYPE_FUSION) and c:IsRace(RACE_DRAGON) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(mg,nil,tp)
end
function s.ritual(e,tp,rg,pool)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local rc=rg:Select(tp,1,1,nil):GetFirst()
 if not rc then return end
 local chosen=Group.CreateGroup()
 local lv=0
 while lv<rc:GetLevel() do
  local viable=Group.CreateGroup()
  for tc in aux.Next(pool) do
   local rest=pool:Clone() rest:RemoveCard(tc)
   chosen:AddCard(tc)
   if s.ritsearch(tp,rc,s.array(rest),1,chosen,lv+tc:GetLevel()) then viable:AddCard(tc) end
   chosen:RemoveCard(tc)
  end
  if #viable==0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
  local tc=viable:Select(tp,1,1,nil):GetFirst()
  if not tc then return end
  chosen:AddCard(tc) pool:RemoveCard(tc) lv=lv+tc:GetLevel()
 end
 rc:SetMaterial(chosen)
 if Duel.SendtoGrave(chosen,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)~=#chosen then return end
 if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,false,POS_FACEUP)>0 then rc:CompleteProcedure() end
end
function s.fusion(e,tp,fg,mg)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local fc=fg:Select(tp,1,1,nil):GetFirst()
 if not fc then return end
 local g=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp)
 if not g or #g==0 then return end
 fc:SetMaterial(g)
 if Duel.SendtoGrave(g,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)~=#g then return end
 if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then fc:CompleteProcedure() end
end
function s.summon(e,tp)
 local mg=Duel.GetMatchingGroup(s.mat,tp,LOCATION_HAND|LOCATION_MZONE,0,nil,e)
 local pool=mg:Filter(s.ritmat,nil,e)
 local rg=Duel.GetMatchingGroup(s.ritualcheck,tp,LOCATION_EXTRA,0,nil,e,tp,pool)
 local fg=Duel.GetMatchingGroup(s.fusioncheck,tp,LOCATION_EXTRA,0,nil,e,tp,mg)
 if #rg==0 and #fg==0 then return end
 if not Duel.SelectYesNo(tp,aux.Stringid(id,4)) then return end
 Duel.BreakEffect()
 if #rg>0 and (#fg==0 or Duel.SelectOption(tp,aux.Stringid(id,5),aux.Stringid(id,6))==0) then s.ritual(e,tp,rg,pool)
 else s.fusion(e,tp,fg,mg) end
end
function s.op(e,tp)
 local c=e:GetHandler()
 local o=e:GetLabel()
 if o==0 then
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local tc=Duel.SelectMatchingCard(tp,s.sf,tp,LOCATION_HAND|LOCATION_GRAVE,0,1,1,nil,e,tp):GetFirst()
  if tc then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) end
 elseif o==1 or o==2 then
  for tc in aux.Next(Duel.GetMatchingGroup(s.toon,tp,LOCATION_MZONE,0,nil)) do
   if o==1 then s.temp(c,tc,EFFECT_UPDATE_ATTACK,1000)
   else s.temp(c,tc,EFFECT_INDESTRUCTABLE_COUNT,function(e,re,r,rp) return (r&REASON_BATTLE)~=0 and 1 or 0 end) end
  end
 elseif o==3 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
  local tc=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil):GetFirst()
  if not tc then return end
  local code=tc:GetOriginalCode()
  s.temp(c,tc,EFFECT_ADD_TYPE,TYPE_TOON)
  local lock=Effect.CreateEffect(c)
  lock:SetType(EFFECT_TYPE_FIELD) lock:SetCode(EFFECT_CANNOT_ACTIVATE)
  lock:SetProperty(EFFECT_FLAG_PLAYER_TARGET) lock:SetTargetRange(0,1)
  lock:SetCondition(function() return Duel.GetTurnPlayer()==1-tp end)
  lock:SetValue(function(e,re,rp) return re:IsActiveType(TYPE_MONSTER) and re:GetHandler():GetOriginalCode()==code end)
  lock:SetReset(RESET_PHASE|PHASE_END,2)
  Duel.RegisterEffect(lock,tp)
  s.summon(e,tp)
 end
end
