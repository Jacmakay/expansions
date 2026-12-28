local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_CANNOT_TO_HAND then slot=8
 elseif code==EFFECT_CANNOT_TO_DECK then slot=7
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019685,slot))
 return e
end
function s.initial_effect(c)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)
 local l=Effect.CreateEffect(c) l:SetType(EFFECT_TYPE_SINGLE) l:SetCode(EFFECT_EQUIP_LIMIT) l:SetProperty(EFFECT_FLAG_CANNOT_DISABLE) l:SetValue(function(e,c) return s.ef(c) end) c:RegisterEffect(l)
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_EQUIP) a:SetCode(EFFECT_UPDATE_ATTACK) a:SetValue(1800)  c:RegisterEffect(a)
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_EQUIP) a:SetCode(EFFECT_CANNOT_TO_HAND) a:SetValue(1)  c:RegisterEffect(packProtectionHint(a))
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_EQUIP) a:SetCode(EFFECT_CANNOT_TO_DECK) a:SetValue(1)  c:RegisterEffect(packProtectionHint(a))

end
function s.ef(c) return c:IsFaceup() and c:IsRace(RACE_WARRIOR) and c:IsAttribute(ATTRIBUTE_LIGHT) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.ef,tp,LOCATION_MZONE,0,1,e:GetHandler()) end end
function s.op(e,tp) local c=e:GetHandler() if not c:IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end local g=Duel.SelectMatchingCard(tp,s.ef,tp,LOCATION_MZONE,0,1,1,c) if #g==0 then return end if Duel.Equip(tp,c,g:GetFirst()) then
 end end

