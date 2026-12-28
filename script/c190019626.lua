-- Rose Xtrella D01 (Rush Duel)
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019626,slot))
 return e
end
function s.initial_effect(c)
 local sp=Effect.CreateEffect(c)
 sp:SetType(EFFECT_TYPE_FIELD)
 sp:SetCode(EFFECT_SPSUMMON_PROC)
 sp:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 sp:SetRange(LOCATION_HAND)
 sp:SetCondition(s.spcon)
 c:RegisterEffect(sp)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_EQUIP)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.rose,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
end

function s.rose(c)
 return c:IsFaceup() and c:IsCode(190019625)
end
function s.spcon(e,c)
 if not c then return true end
 local tp=c:GetControler()
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.rose,tp,LOCATION_MZONE,0,1,nil)
end
function s.operation(e,tp)
 local c=e:GetHandler()
 if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 local tc=Duel.SelectMatchingCard(tp,s.rose,tp,LOCATION_MZONE,0,1,1,c):GetFirst()
 if not tc or not Duel.Equip(tp,c,tc,true) then return end
 local lim=Effect.CreateEffect(c)
 lim:SetType(EFFECT_TYPE_SINGLE)
 lim:SetCode(EFFECT_EQUIP_LIMIT)
 lim:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 lim:SetValue(function(_,target) return target==tc end)
 lim:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(lim)
 for _,pair in ipairs({{EFFECT_UPDATE_ATTACK,1500},{EFFECT_UPDATE_DEFENSE,1500},
  {EFFECT_INDESTRUCTABLE_EFFECT,aux.indoval},{EFFECT_EXTRA_ATTACK_MONSTER,1}}) do
  local x=Effect.CreateEffect(c)
  x:SetType(EFFECT_TYPE_EQUIP)
  x:SetCode(pair[1])
  x:SetValue(pair[2])
  x:SetReset(RESET_EVENT|RESETS_STANDARD)
  c:RegisterEffect(packProtectionHint(x))
 end
end
