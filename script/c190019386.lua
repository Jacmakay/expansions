-- Parabellum — I'll Show You War, Belthos!!!
-- Creation Pack 3 Over Tempest
local s,id=GetID()
local BASE=190019477
local EIN=190019039
local ZERO=190019069
local RIT=190019385
local M,G,H,X=LOCATION_MZONE,LOCATION_GRAVE,LOCATION_HAND,LOCATION_EXTRA
local function selectcards(tp,f,loc,opp,min,max,hint,...)
 Duel.Hint(HINT_SELECTMSG,tp,hint)
 return Duel.SelectMatchingCard(tp,f,tp,loc,opp,min,max,nil,...)
end
local function apply(c,src,code,val)
 local e=Effect.CreateEffect(src)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(code)
 if val~=nil then e:SetValue(val) end
 e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(e)
end
local function hikaru(c)
 return c:IsFaceup() and c:IsCode(BASE,RIT)
end
local function discard(e,tp,eg,ep,ev,re,r,rp,chk)
 local function f(c) return c:IsMonster() and c:IsAbleToGraveAsCost() end
 if chk==0 then return Duel.IsExistingMatchingCard(f,tp,H,0,1,nil) end
 Duel.SendtoGrave(selectcards(tp,f,H,0,1,1,HINTMSG_TOGRAVE),REASON_COST)
end
s.listed_names={BASE,RIT}
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOGRAVE|CATEGORY_DRAW)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.mat(c)
 return c:IsFaceup() and c:IsMonster() and c:HasLevel() and c:IsAbleToGrave()
  and c:IsCanBeRitualMaterial()
end
function s.valid(sg,e,tp,rc)
 if #sg==1 and sg:GetFirst():GetOriginalCode()==BASE then
  return Duel.GetLocationCountFromEx(tp,tp,sg,rc)>0
 end
 local sum=0
 for tc in aux.Next(sg) do sum=sum+tc:GetLevel() end
 if sum<12 then return false end
 for tc in aux.Next(sg) do if sum-tc:GetLevel()>=12 then return false end end
 return Duel.GetLocationCountFromEx(tp,tp,sg,rc)>0
end
function s.ritfilter(c,e,tp,g)
 return c:IsCode(RIT) and c:IsType(TYPE_RITUAL)
  and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true,POS_FACEUP)
  and aux.SelectUnselectGroup(g,e,tp,1,#g,function(sg) return s.valid(sg,e,tp,c) end,0)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.mat,tp,M,0,nil)
 if chk==0 then return #g>0 and Duel.IsExistingMatchingCard(s.ritfilter,tp,X,0,1,nil,e,tp,g) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,X)
end
function s.operation(e,tp)
 local g=Duel.GetMatchingGroup(s.mat,tp,M,0,nil)
 if #g==0 then return end
 local rc=selectcards(tp,s.ritfilter,X,0,1,1,HINTMSG_SPSUMMON,e,tp,g):GetFirst()
 if not rc then return end
 local sg=aux.SelectUnselectGroup(g,e,tp,1,#g,function(sg) return s.valid(sg,e,tp,rc) end,1,tp,HINTMSG_TOGRAVE)
 if not sg or #sg==0 then return end
 local baseonly=#sg==1 and sg:GetFirst():GetOriginalCode()==BASE
 rc:SetMaterial(sg)
 if Duel.SendtoGrave(sg,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)~=#sg then return end
 if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then
  rc:CompleteProcedure()
  if baseonly then Duel.BreakEffect(); Duel.Draw(tp,1,REASON_EFFECT) end
 end
end
