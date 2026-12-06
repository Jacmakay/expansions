-- Wota Zero Mode Parabellum
-- Creation Pack 3 Over Tempest; draft, not gameplay tested
local s,id=GetID()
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

-- Ein Sof Ritter: provisional code inferred from RD/KP26-JP035.
-- Verify this code and alternate artwork IDs in your installed CDB.
local RITTER=160026035
s.listed_names={190019039,190019477,RITTER}
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD); e:SetCode(EFFECT_SPSUMMON_PROC)
 e:SetProperty(EFFECT_FLAG_UNCOPYABLE); e:SetRange(H)
 e:SetCondition(s.spcon); e:SetOperation(s.spop); c:RegisterEffect(e)
 register(c,true,s.cost,s.target,s.operation,CATEGORY_SPECIAL_SUMMON|CATEGORY_DESTROY,false)
end
function s.mat(c)
 return c:IsFaceup() and c:IsAbleToGraveAsCost() and
  ((c:IsLevel(2) and c:IsRace(RACE_GALAXY)) or c:IsCode(190019039,RITTER))
end
function s.spcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 return Duel.GetLocationCount(tp,M)>-1 and exists(tp,s.mat,M,0,1,nil)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
 local g=choose(tp,s.mat,M,0,1,1,HINTMSG_TOGRAVE,nil)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 return recycle(e,tp,2,nil,chk)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return canrevive(e,tp,ein,G) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,G)
end
function s.operation(e,tp)
 if not revive(e,tp,ein,G,false) then return end
 if not exists(tp,harbinger,M,0,1,nil) then return end
 if Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) then
  Duel.BreakEffect()
  Duel.Destroy(choose(tp,aux.TRUE,0,LOCATION_ONFIELD,1,1,HINTMSG_DESTROY,nil),REASON_EFFECT)
 end
end
