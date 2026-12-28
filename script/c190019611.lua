-- Vex Perfect Ryu Force: Shadow Cladgias | Rush Duel
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019611,slot))
 return e
end
function s.initial_effect(c)

 local sp=Effect.CreateEffect(c)
 sp:SetType(EFFECT_TYPE_FIELD)
 sp:SetCode(EFFECT_SPSUMMON_PROC)
 sp:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 sp:SetRange(LOCATION_HAND)
 sp:SetCondition(s.spcon)
 sp:SetOperation(s.spop)
 c:RegisterEffect(sp)
 local armor=Effect.CreateEffect(c)
 armor:SetType(EFFECT_TYPE_SINGLE)
 armor:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 armor:SetRange(LOCATION_MZONE)
 armor:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 armor:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end)
 c:RegisterEffect(packProtectionHint(armor))

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.pay(tc,tp)
 return (tc:IsAttribute(ATTRIBUTE_DARK) and tc:IsRace(RACE_DRAGON|RACE_HIGHDRAGON) and tc:IsLevelAbove(7)) and tc:IsAbleToGraveAsCost()
  and (tc:IsLocation(LOCATION_HAND) or tc:IsFaceup()) and Duel.GetMZoneCount(tp,tc)>0
end
function s.spcon(e,c)
 if not c then return true end
 local tp=c:GetControler()
 return Duel.IsExistingMatchingCard(s.pay,tp,LOCATION_MZONE,0,1,c,tp)
end
function s.spop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.pay,tp,LOCATION_MZONE,0,1,1,e:GetHandler(),tp)
 Duel.SendtoGrave(g,REASON_COST)
end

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

function s.flip(tc) return s.enemy(tc) and tc:IsCanTurnSet() end
function s.dragon(tc) return s.enemy(tc) and tc:IsAttribute(ATTRIBUTE_DARK) and tc:IsRace(RACE_DRAGON|RACE_HIGHDRAGON) end

function s.operation(e,tp)
 local c=e:GetHandler()

 local g=Duel.GetMatchingGroup(s.flip,tp,0,LOCATION_MZONE,nil)
 if #g>0 and Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1))==0 then
  Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE)
 elseif c:IsFaceup() and c:IsRelateToEffect(e) then
  s.temp(c,c,EFFECT_UPDATE_ATTACK,1000*Duel.GetMatchingGroupCount(s.dragon,tp,LOCATION_MZONE,0,nil))
 end
end
