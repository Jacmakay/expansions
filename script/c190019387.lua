-- Encounter: War Vs Parabellum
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
 e:SetCategory(CATEGORY_ATKCHANGE)
 e:SetCondition(s.condition)
 e:SetCost(discard)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.condition(e,tp) return Duel.IsExistingMatchingCard(hikaru,tp,M,0,1,nil) end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,M,1,nil) end
end
function s.operation(e,tp)
 local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,M,nil)
 local total=0
 for tc in aux.Next(g) do
  local before=math.max(0,tc:GetAttack())
  if before>0 then
   apply(tc,e:GetHandler(),EFFECT_UPDATE_ATTACK,-math.floor(before/2))
   total=total+math.max(0,before-tc:GetAttack())
  end
 end
 if total<=0 then return end
 local tc=selectcards(tp,hikaru,M,0,1,1,HINTMSG_FACEUP):GetFirst()
 if tc then Duel.BreakEffect(); apply(tc,e:GetHandler(),EFFECT_UPDATE_ATTACK,total) end
end
