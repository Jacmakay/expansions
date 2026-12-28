-- Quintet Magician (Rush Duel)
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019602,slot))
 return e
end
function s.initial_effect(c)

 c:EnableReviveLimit()
 Fusion.AddProcMixRep(c,false,true,aux.FilterBoolFunctionEx(Card.IsRace,RACE_SPELLCASTER),5,5)
 local check=Effect.CreateEffect(c)
 check:SetType(EFFECT_TYPE_SINGLE)
 check:SetCode(EFFECT_MATERIAL_CHECK)
 check:SetValue(s.check)
 c:RegisterEffect(check)

 for _,code in ipairs({EFFECT_UNRELEASABLE_SUM,EFFECT_UNRELEASABLE_NONSUM,EFFECT_INDESTRUCTABLE_EFFECT}) do
  local p=Effect.CreateEffect(c)
  p:SetType(EFFECT_TYPE_SINGLE)
  p:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
  p:SetRange(LOCATION_MZONE)
  p:SetCode(code)
  p:SetValue(1)
  c:RegisterEffect(packProtectionHint(p))
 end

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCategory(CATEGORY_DESTROY)
 e:SetCondition(s.condition)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.check(e,c)
 local g=c:GetMaterial()
 if #g==5 and g:GetClassCount(Card.GetCode)==5 and g:IsExists(Card.IsRace,5,nil,RACE_SPELLCASTER) then
  c:RegisterFlagEffect(id,RESET_EVENT|(RESETS_STANDARD&~RESET_TOFIELD)|RESET_PHASE|PHASE_END,0,1)
 end
end
function s.condition(e,tp)
 local c=e:GetHandler()
 return c:IsSummonType(SUMMON_TYPE_FUSION) and c:IsStatus(STATUS_SPSUMMON_TURN) and c:GetFlagEffect(id)>0
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0 end
end

function s.operation(e,tp)
 local g=Duel.GetFieldGroup(tp,0,LOCATION_ONFIELD)
 if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
end
