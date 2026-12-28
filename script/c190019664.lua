local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019664,slot))
 return e
end
local VOID_REQUIEM=160010025
local VOIUZEM=190019525
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,VOID_REQUIEM,VOID_REQUIEM,VOIUZEM)
 Fusion.AddContactProc(c,s.contact,s.contactop,nil,nil,SUMMON_TYPE_FUSION,nil,false)
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_INDESTRUCTABLE_EFFECT) a:SetCondition(s.pc) a:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end) c:RegisterEffect(packProtectionHint(a))
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1,id) e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)
end
function s.contact(tp) return Duel.GetMatchingGroup(function(c) return c:IsFaceup() and c:IsAbleToDeckOrExtraAsCost() end,tp,LOCATION_MZONE,0,nil) end
function s.contactop(g,tp) Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL) end
function s.pc(e) return Duel.IsExistingMatchingCard(Card.IsFacedown,e:GetHandlerPlayer(),LOCATION_SZONE,0,1,nil) end
function s.cf(c) return c:IsRace(RACE_GALAXY) and c:IsLevelAbove(8) and (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and c:IsAbleToGraveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_HAND|LOCATION_MZONE,0,1,nil) end
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_HAND|LOCATION_MZONE,0,1,1,nil),REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD|LOCATION_GRAVE,1,nil) end end
function s.op(e,tp) Duel.SendtoDeck(Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD|LOCATION_GRAVE,1,2,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
