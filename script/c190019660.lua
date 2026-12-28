-- Amelia, Toon Force Awakening
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_INDESTRUCTABLE_COUNT then slot=7
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019660,slot))
 return e
end
function s.initial_effect(c)
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_FIELD) p:SetCode(EFFECT_SPSUMMON_PROC)
 p:SetProperty(EFFECT_FLAG_UNCOPYABLE) p:SetRange(LOCATION_HAND)
 p:SetCondition(s.spcon) p:SetOperation(s.spop)
 c:RegisterEffect(p)
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE) a:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 a:SetRange(LOCATION_MZONE) a:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 a:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end)
 c:RegisterEffect(packProtectionHint(a))
 local b=a:Clone()
 b:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
 b:SetValue(function(e,re,r,rp) return (r&REASON_BATTLE)~=0 and 1 or 0 end)
 c:RegisterEffect(packProtectionHint(b))
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1,id)
 e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.base(c) return c:IsFaceup() and c:IsCode(190019659) and c:IsAbleToGraveAsCost() end
function s.spcon(e,c)
 if not c then return true end
 return Duel.IsExistingMatchingCard(s.base,c:GetControler(),LOCATION_MZONE,0,1,nil)
end
function s.spop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.base,tp,LOCATION_MZONE,0,1,1,nil),REASON_COST)
end
function s.cf(c) return c:IsMonster() and c:IsAbleToGraveAsCost() and (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_HAND|LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_HAND|LOCATION_MZONE,0,1,1,nil),REASON_COST)
end
function s.toon(c) return c:IsFaceup() and c:IsType(TYPE_TOON) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,nil) end
end
function s.op(e,tp)
 local g=Duel.GetMatchingGroup(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,nil)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
 if Duel.SendtoHand(g:Select(tp,1,2,nil),nil,REASON_EFFECT)==0 then return end
 local n=Duel.GetMatchingGroupCount(s.toon,tp,LOCATION_MZONE,0,nil)
 if n>0 then Duel.BreakEffect() Duel.Draw(tp,n,REASON_EFFECT) end
end
