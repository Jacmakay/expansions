-- Horaktia - Reincarnation of Horakthy
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019194,slot))
 return e
end
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCode(EFFECT_ADD_ATTRIBUTE)
 e1:SetValue(ATTRIBUTE_EARTH)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e2:SetValue(function(e,re,rp) return re:IsMonsterEffect() and rp==1-e:GetHandlerPlayer() end)
 c:RegisterEffect(packProtectionHint(e2))
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_DISABLE|CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end

-- The text gives no negation duration. Use end of turn as a provisional interpretation.
-- EDOPro disables the whole card rather than only its passive effects; this is an approximation.
function s.disablefilter(c)
 return c:IsFaceup() and not c:IsDisabled() and (c:IsType(TYPE_EFFECT) or c:IsType(TYPE_CONTINUOUS|TYPE_FIELD|TYPE_EQUIP))
end
function s.destroyfilter(c,source)
 return c~=source and c:IsFaceup() and not c:IsAttribute(ATTRIBUTE_LIGHT)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local g=Duel.GetMatchingGroup(s.destroyfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil,e:GetHandler())
 if #g>0 then Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0) end
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local g=Duel.GetMatchingGroup(s.disablefilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
 for tc in aux.Next(g) do
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_DISABLE)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
  tc:RegisterEffect(e1)
  local e2=e1:Clone()
  e2:SetCode(EFFECT_DISABLE_EFFECT)
  tc:RegisterEffect(e2)
 end
 Duel.BreakEffect()
 local dg=Duel.GetMatchingGroup(s.destroyfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil,c)
 if #dg>0 then Duel.Destroy(dg,REASON_EFFECT) end
end
