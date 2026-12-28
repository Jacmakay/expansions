local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_CANNOT_TO_DECK then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019650,slot))
 return e
end
function s.initial_effect(c)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_ACTIVATE) e:SetCode(EVENT_FREE_CHAIN) c:RegisterEffect(e)
 for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE,EFFECT_CANNOT_TO_DECK}) do
  local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_FIELD) a:SetCode(code) a:SetRange(LOCATION_FZONE) a:SetTargetRange(LOCATION_MZONE,0) a:SetTarget(s.f)
  if code==EFFECT_CANNOT_TO_DECK then a:SetValue(s.protect) else a:SetValue(800) end
  c:RegisterEffect(packProtectionHint(a))
 end
end
function s.f(e,c) return c:IsFaceup() and c:IsLevelAbove(8) and c:IsRace(RACE_GALAXY|(RACE_CELESTIALWARRIOR or 0)) end
function s.protect(e,re,r,rp) return (r&REASON_EFFECT)~=0 and rp~=e:GetHandlerPlayer() end
