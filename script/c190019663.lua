-- Amelia, Toon Full Nova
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
 e:SetDescription(aux.Stringid(190019663,slot))
 return e
end
function s.initial_effect(c)
 c:EnableReviveLimit()
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE) a:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 a:SetRange(LOCATION_MZONE) a:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 a:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end)
 c:RegisterEffect(packProtectionHint(a))
 local b=a:Clone()
 b:SetCode(EFFECT_CANNOT_TO_DECK)
 b:SetValue(function(e,tc,rp,r,re) return (r&REASON_EFFECT)~=0 and re~=nil and re:GetHandlerPlayer()~=tc:GetControler() end)
 c:RegisterEffect(packProtectionHint(b))
 local b2=b:Clone() do local f,g=b2:GetProperty() b2:SetProperty(f & ~EFFECT_FLAG_CLIENT_HINT,g) b2:SetDescription(0) end b2:SetCode(EFFECT_CANNOT_TO_HAND) c:RegisterEffect(b2)
 local atk=a:Clone() do local f,g=atk:GetProperty() atk:SetProperty(f & ~EFFECT_FLAG_CLIENT_HINT,g) atk:SetDescription(0) end
 atk:SetCode(EFFECT_UPDATE_ATTACK) atk:SetValue(s.atk)
 c:RegisterEffect(atk)
 local t=Effect.CreateEffect(c)
 t:SetType(EFFECT_TYPE_FIELD) t:SetCode(EFFECT_ADD_TYPE) t:SetRange(LOCATION_MZONE)
 t:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE) t:SetTarget(function(e,tc) return tc:IsFaceup() end)
 t:SetValue(TYPE_TOON) c:RegisterEffect(t)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_DUEL)
 e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.atk(e,c)
 local races,attrs=0,0
 for tc in aux.Next(Duel.GetMatchingGroup(Card.IsMonster,0,LOCATION_GRAVE,LOCATION_GRAVE,nil)) do
  races=races|tc:GetRace() attrs=attrs|tc:GetAttribute()
 end
 local n=0
 while races~=0 do races=races&(races-1) n=n+1 end
 while attrs~=0 do attrs=attrs&(attrs-1) n=n+1 end
 return n*300
end
function s.cf(c) return c:IsMonster() and c:IsType(TYPE_TOON) and c:IsAbleToDeckOrExtraAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,3,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,3,3,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.sf(c,e,tp)
 return c:IsCode(190019662) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0 and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.sf,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
end
function s.op(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,s.sf,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()
 if tc and Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then tc:CompleteProcedure() end
end
