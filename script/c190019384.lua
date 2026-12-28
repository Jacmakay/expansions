-- Harbinger of Parabellum — Eternal Warfare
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
s.listed_names={BASE,EIN,ZERO}
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetCode(EFFECT_SPSUMMON_PROC)
 e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e:SetRange(H)
 e:SetCondition(s.spcon)
 e:SetOperation(s.spop)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_CHANGE_CODE)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(M)
 e1:SetValue(BASE)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetDescription(aux.Stringid(id,9))
 e2:SetRange(M)
 e2:SetCountLimit(1)
 e2:SetCost(s.cost)
 e2:SetOperation(s.operation)
 c:RegisterEffect(e2)
end
function s.mat(c,tp)
 return c:IsFaceup() and c:IsCode(BASE) and c:IsAbleToGraveAsCost()
  and Duel.GetMZoneCount(tp,c)>0
end
function s.spcon(e,c)
 if not c then return true end
 local tp=c:GetControler()
 return Duel.IsExistingMatchingCard(s.mat,tp,M,0,1,nil,tp)
end
function s.spop(e,tp)
 local g=selectcards(tp,s.mat,M,0,1,1,HINTMSG_TOGRAVE,tp)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.filter(c)
 return c:IsCode(EIN,ZERO) and c:IsAbleToDeckOrExtraAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,G,0,1,nil) end
 Duel.SendtoDeck(selectcards(tp,s.filter,G,0,1,1,HINTMSG_TODECK),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.operation(e,tp)
 local c=e:GetHandler()
 if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
 apply(c,c,EFFECT_ATTACK_ALL,1)
 apply(c,c,EFFECT_PIERCE)
end
