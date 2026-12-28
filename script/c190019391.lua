-- Harbinger of Parabellum — No Longer a Cry Baby
-- Creation Pack 3 Over Tempest; draft, not gameplay tested
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019391,slot))
 return e
end
local M,G,H=LOCATION_MZONE,LOCATION_GRAVE,LOCATION_HAND
local function exists(tp,f,loc,opp,n,exc,...)
 return Duel.IsExistingMatchingCard(f,tp,loc,opp,n or 1,exc,...)
end
local function choose(tp,f,loc,opp,lo,hi,hint,exc,...)
 Duel.Hint(HINT_SELECTMSG,tp,hint)
 return Duel.SelectMatchingCard(tp,f,tp,loc,opp,lo,hi,exc,...)
end
local function recycle_filter(c,race)
 return c:IsMonster() and (not race or c:IsRace(race)) and c:IsAbleToDeckOrExtraAsCost()
end
local function recycle(e,tp,n,race,chk)
 if chk==0 then return exists(tp,recycle_filter,G,0,n,nil,race) end
 Duel.SendtoDeck(choose(tp,recycle_filter,G,0,n,n,HINTMSG_TODECK,nil,race),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
local function spfilter(c,e,tp,filter)
 return filter(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
local function canrevive(e,tp,filter,loc)
 return Duel.GetLocationCount(tp,M)>0 and exists(tp,spfilter,loc or G,0,1,nil,e,tp,filter)
end
local function revive(e,tp,filter,loc,optional)
 if not canrevive(e,tp,filter,loc) then return false end
 if optional and not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return false end
 local tc=choose(tp,spfilter,loc or G,0,1,1,HINTMSG_SPSUMMON,nil,e,tp,filter):GetFirst()
 return tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0
end
local function register(c,monster,cost,tg,op,category,hard)
 local e=Effect.CreateEffect(c)
 e:SetType(monster and EFFECT_TYPE_IGNITION or EFFECT_TYPE_ACTIVATE)
 if monster then e:SetRange(M); e:SetCountLimit(1) else e:SetCode(EVENT_FREE_CHAIN) end
 if hard then e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH) end
 e:SetCategory(category)
 if cost then e:SetCost(cost) end
 e:SetTarget(tg); e:SetOperation(op); c:RegisterEffect(e)
end
local function ein(c) return c:IsCode(190019039) end
local function darkmachine(c) return c:IsMonster() and c:IsLevel(8) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_MACHINE) end
local function harbinger(c) return c:IsFaceup() and c:IsCode(190019477) end
local function monster_discard(c) return c:IsMonster() and c:IsAbleToGraveAsCost() end

s.listed_names={190019477,190019039}
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,true,190019477,190019039)
 Fusion.AddContactProc(c,s.contactgroup,s.contactop,nil,nil,SUMMON_TYPE_FUSION)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE); e:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e:SetProperty(EFFECT_FLAG_SINGLE_RANGE); e:SetRange(M)
 e:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end)
 c:RegisterEffect(packProtectionHint(e))
 register(c,true,s.cost,s.target,s.operation,CATEGORY_DESTROY|CATEGORY_SPECIAL_SUMMON,false)
end
function s.contactfilter(c)
 return c:IsFaceup() and c:IsAbleToDeckOrExtraAsCost()
end
function s.contactgroup(tp)
 return Duel.GetMatchingGroup(s.contactfilter,tp,M,0,nil)
end
function s.contactop(g,tp,fc)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 return recycle(e,tp,2,RACE_GALAXY|RACE_MACHINE|RACE_CYBORG,chk)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
 if #g>0 then Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,1-tp,LOCATION_ONFIELD) end
end
function s.operation(e,tp)
 local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
 if #g>0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local dg=g:Select(tp,1,math.min(2,#g),nil)
  if Duel.Destroy(dg,REASON_EFFECT)>0 then
   Duel.BreakEffect(); revive(e,tp,darkmachine,G,true)
  end
 end
 local c=e:GetHandler()
 if c:IsFaceup() and c:IsRelateToEffect(e) then
  local e1=Effect.CreateEffect(c); e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_EXTRA_ATTACK); e1:SetValue(1)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
  c:RegisterEffect(e1)
 end
end
