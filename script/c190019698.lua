-- Niva, Seraphim of Arcane Earth | Rush Duel
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_CANNOT_TO_HAND then slot=7
 elseif code==EFFECT_CANNOT_TO_DECK then slot=6
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019698,slot))
 return e
end
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,true,190019696,s.rock,s.rock)
 local armor=Effect.CreateEffect(c)
 armor:SetType(EFFECT_TYPE_SINGLE)
 armor:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 armor:SetRange(LOCATION_MZONE)
 armor:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 armor:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end)
 c:RegisterEffect(packProtectionHint(armor))

 for _,code in ipairs({EFFECT_CANNOT_TO_HAND,EFFECT_CANNOT_TO_DECK}) do
  local guard=armor:Clone()
  guard:SetCode(code)
  guard:SetValue(function(e,tc,rp,r,re)
   return (r&REASON_EFFECT)~=0 and re~=nil and re:GetHandlerPlayer()~=tc:GetControler()
  end)
  c:RegisterEffect(packProtectionHint(guard))
 end

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.rock(tc,fc,st,tp) return tc:IsRace(RACE_ROCK,fc,st,tp) end

function s.recycle(c)
 return c:IsAbleToDeckOrExtraAsCost() and (true)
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
 c:RegisterEffect(packProtectionHint(ef))
end

function s.enemy(tc)
 return tc:IsFaceup() and tc:IsNotMaximumModeSide()
end
function s.enemies(tp)
 return Duel.GetMatchingGroup(s.enemy,tp,0,LOCATION_MZONE,nil)
end

function s.operation(e,tp)
 local c=e:GetHandler()

 for tc in aux.Next(s.enemies(tp)) do s.temp(tc,c,EFFECT_UPDATE_ATTACK,-500*tc:GetLevel()) end
 if c:IsFaceup() and c:IsRelateToEffect(e) then
  s.temp(c,c,EFFECT_ATTACK_ALL,1)
  s.temp(c,c,EFFECT_PIERCE)
 end
end
