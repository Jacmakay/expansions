--I-A-G Deus Machina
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
 e:SetDescription(aux.Stringid(190019501,slot))
 return e
end
function s.maxmat(c,fc,sub,mg,sg,tp)
 return c:IsType(TYPE_MAXIMUM) or c:IsCode(190019504)
end
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,190019502,s.maxmat,s.maxmat)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
 e:SetCode(EVENT_SPSUMMON_SUCCESS)
 e:SetOperation(s.mark)
 c:RegisterEffect(e)
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE)
 a:SetCode(EFFECT_UPDATE_ATTACK)
 a:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 a:SetRange(LOCATION_MZONE)
 a:SetCondition(s.prot)
 a:SetValue(2000)
 c:RegisterEffect(a)
 local b=a:Clone()
 b:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 b:SetValue(1)
 c:RegisterEffect(packProtectionHint(b))
 local x=Effect.CreateEffect(c)
 x:SetDescription(aux.Stringid(id,0))
 x:SetType(EFFECT_TYPE_IGNITION)
 x:SetRange(LOCATION_MZONE)
 x:SetCountLimit(1)
 x:SetCost(s.cost)
 x:SetTarget(s.tg)
 x:SetOperation(s.op)
 c:RegisterEffect(x)
end
function s.mark(e)
 local c=e:GetHandler()
 if c:IsSummonType(SUMMON_TYPE_FUSION) and c:GetMaterial():IsExists(Card.WasMaximumMode,1,nil) then
  c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
 end
end
function s.prot(e) return e:GetHandler():GetFlagEffect(id)>0 end
function s.costfilter(c) return c:IsRace(RACE_MACHINE) and c:IsAbleToDeckAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE,0,3,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_GRAVE,0,3,3,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.rec(c) return c:IsType(TYPE_MAXIMUM) and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return true end end
function s.op(e,tp)
 local c=e:GetHandler()
 local opt=1
 if Duel.IsExistingMatchingCard(s.rec,tp,LOCATION_GRAVE,0,1,nil) then opt=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2)) end
 if opt==0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,s.rec,tp,LOCATION_GRAVE,0,1,3,nil)
  Duel.SendtoHand(g,nil,REASON_EFFECT)
  Duel.ConfirmCards(1-tp,g)
 elseif c:IsRelateToEffect(e) and c:IsFaceup() then
  local a=Effect.CreateEffect(c)
  a:SetType(EFFECT_TYPE_SINGLE)
  a:SetCode(EFFECT_UPDATE_ATTACK)
  a:SetValue(3000)
  a:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,2)
  c:RegisterEffect(a)
  local b=a:Clone()
  b:SetCode(EFFECT_CANNOT_TO_DECK)
  b:SetValue(1)
  c:RegisterEffect(packProtectionHint(b))
  local d=b:Clone() do local f,g=d:GetProperty() d:SetProperty(f & ~EFFECT_FLAG_CLIENT_HINT,g) d:SetDescription(0) end
  d:SetCode(EFFECT_CANNOT_TO_HAND)
  c:RegisterEffect(d)
 end
end
