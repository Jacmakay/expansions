-- Harbinger of Parabellum — Dragonic Warfare
-- Creation Pack 3 Over Tempest
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_CANNOT_TO_DECK then slot=7
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019385,slot))
 return e
end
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
 c:RegisterEffect(packProtectionHint(e))
end
local function hikaru(c)
 return c:IsFaceup() and c:IsCode(BASE,RIT)
end
local function discard(e,tp,eg,ep,ev,re,r,rp,chk)
 local function f(c) return c:IsMonster() and c:IsAbleToGraveAsCost() end
 if chk==0 then return Duel.IsExistingMatchingCard(f,tp,H,0,1,nil) end
 Duel.SendtoGrave(selectcards(tp,f,H,0,1,1,HINTMSG_TOGRAVE),REASON_COST)
end
s.listed_names={190019386}
function s.initial_effect(c)
 c:EnableReviveLimit()
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e:SetRange(M)
 e:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end)
 c:RegisterEffect(packProtectionHint(e))
 -- On-field protection against opponent's effects that would return it to the Extra Deck.
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_CANNOT_TO_DECK)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(M)
 e1:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end)
 c:RegisterEffect(packProtectionHint(e1))
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetDescription(aux.Stringid(id,9))
 e2:SetRange(M)
 e2:SetCountLimit(1)
 e2:SetCost(s.cost)
 e2:SetOperation(s.operation)
 c:RegisterEffect(e2)
end
function s.filter(c)
 return c:IsMonster() and c:IsRace(RACE_GALAXY) and c:IsAbleToDeckOrExtraAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,G,0,2,nil) end
 Duel.SendtoDeck(selectcards(tp,s.filter,G,0,2,2,HINTMSG_TODECK),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.operation(e,tp)
 local c=e:GetHandler()
 if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
 apply(c,c,EFFECT_EXTRA_ATTACK,2)
 apply(c,c,EFFECT_PIERCE)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_ACTIVATE)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e1:SetRange(M)
 e1:SetTargetRange(0,1)
 e1:SetCondition(function(e) return Duel.GetAttacker()==e:GetHandler() end)
 e1:SetValue(function(e,re,tp) return re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_TRAP) end)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(e1)
end
