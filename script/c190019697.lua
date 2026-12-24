-- U-T-W Master Diamond | Rush Duel
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,true,s.rock,s.rock)
 local armor=Effect.CreateEffect(c)
 armor:SetType(EFFECT_TYPE_SINGLE)
 armor:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 armor:SetRange(LOCATION_MZONE)
 armor:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 armor:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end)
 c:RegisterEffect(armor)

 for _,code in ipairs({EFFECT_CANNOT_TO_HAND,EFFECT_CANNOT_TO_DECK}) do
  local guard=armor:Clone()
  guard:SetCode(code)
  guard:SetValue(function(e,tc,rp,r,re)
   return (r&REASON_EFFECT)~=0 and re~=nil and re:GetHandlerPlayer()~=tc:GetControler()
  end)
  c:RegisterEffect(guard)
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
 c:RegisterEffect(ef)
end
function s.count(tc) return tc:IsRace(RACE_ROCK) or (tc:IsRace(RACE_GALAXY) and tc:IsAttribute(ATTRIBUTE_DARK) and tc:IsDefense(1300)) end

function s.operation(e,tp)
 local c=e:GetHandler()

 if c:IsRelateToEffect(e) and c:IsFaceup() then
  s.temp(c,c,EFFECT_UPDATE_ATTACK,300*Duel.GetMatchingGroupCount(s.count,tp,LOCATION_GRAVE,0,nil))
 end
end
