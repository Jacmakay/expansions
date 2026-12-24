-- Jointech Lupus Rex | Rush Duel
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,true,160009019,{160027037,190019691})
 local armor=Effect.CreateEffect(c)
 armor:SetType(EFFECT_TYPE_SINGLE)
 armor:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 armor:SetRange(LOCATION_MZONE)
 armor:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 armor:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end)
 c:RegisterEffect(armor)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.recycle(c)
 return c:IsAbleToDeckOrExtraAsCost() and (c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_EARTH))
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.recycle,tp,LOCATION_GRAVE,0,3,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.recycle,tp,LOCATION_GRAVE,0,3,3,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.temp(c,source,code,value)
 local ef=Effect.CreateEffect(source)
 ef:SetType(EFFECT_TYPE_SINGLE)
 ef:SetCode(code)
 if value~=nil then ef:SetValue(value) end
 ef:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(ef)
end

function s.operation(e,tp)
 local c=e:GetHandler()

 if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
 s.temp(c,c,EFFECT_UPDATE_ATTACK,2000)
 s.temp(c,c,EFFECT_EXTRA_ATTACK_MONSTER,1)
 if c:IsSummonType(SUMMON_TYPE_FUSION) and c:GetMaterial():IsExists(Card.IsCode,1,nil,190019691) then
  s.temp(c,c,EFFECT_UPDATE_ATTACK,1500)
  s.temp(c,c,EFFECT_PIERCE)
 end
end
