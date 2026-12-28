-- Dawn, Sovereign of Absolute Destruction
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
 e:SetDescription(aux.Stringid(190019829,slot))
 return e
end
local standard=RESET_EVENT|RESETS_STANDARD
local function haslevel(c)
 return c:IsMonster() and not c:IsType(TYPE_XYZ|TYPE_LINK)
end
local function zero(c)
 return haslevel(c) and c:GetLevel()==0
end
function s.initial_effect(c)
 c:EnableReviveLimit()
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_SINGLE)
 e0:SetCode(EFFECT_ALLOW_NEGATIVE)
 e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e0:SetValue(1)
 c:RegisterEffect(e0)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_CHANGE_LEVEL_FINAL)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
 e1:SetValue(0)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetValue(aux.indoval)
 c:RegisterEffect(packProtectionHint(e2))
 local e3=e2:Clone()
 e3:SetCode(EFFECT_CANNOT_TO_DECK)
 e3:SetValue(function(e,tc,p,r,re) return p~=e:GetHandlerPlayer() and (r&REASON_EFFECT)~=0 end)
 c:RegisterEffect(packProtectionHint(e3))
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_SINGLE)
 e4:SetCode(EFFECT_UPDATE_ATTACK)
 e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e4:SetRange(LOCATION_MZONE)
 e4:SetValue(s.atkval)
 c:RegisterEffect(e4)
 -- Flag every successful Special Summon, including revival from the GY.
 local e5=Effect.CreateEffect(c)
 e5:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 e5:SetCode(EVENT_SPSUMMON_SUCCESS)
 e5:SetOperation(s.mark)
 c:RegisterEffect(e5)
 local e6=Effect.CreateEffect(c)
 e6:SetType(EFFECT_TYPE_IGNITION)
 e6:SetRange(LOCATION_MZONE)
 e6:SetCountLimit(1)
 e6:SetCategory(CATEGORY_ATKCHANGE)
 e6:SetCondition(s.condition)
 e6:SetTarget(s.target)
 e6:SetOperation(s.operation)
 c:RegisterEffect(e6)
end
function s.atkval(e,c)
 local tp=e:GetHandlerPlayer()
 local field=Duel.GetMatchingGroupCount(function(tc) return tc:IsFaceup() and zero(tc) end,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
 local gy=Duel.GetMatchingGroupCount(zero,tp,LOCATION_GRAVE,LOCATION_GRAVE,nil)
 return (field+gy)*300
end
function s.mark(e,tp,eg,ep,ev,re,r,rp)
 e:GetHandler():RegisterFlagEffect(id,standard|RESET_PHASE|PHASE_END,0,1)
end
function s.condition(e,tp)
 return e:GetHandler():GetFlagEffect(id)>0
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  return Duel.IsExistingMatchingCard(function(tc) return tc:IsFaceup() and haslevel(tc) and tc:GetLevel()~=0 end,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
   or Duel.IsExistingMatchingCard(Card.HasNonZeroAttack,tp,0,LOCATION_MZONE,1,nil)
 end
end
local function register_change(source,tc,code,value)
 local x=Effect.CreateEffect(source)
 x:SetType(EFFECT_TYPE_SINGLE)
 x:SetCode(code)
 x:SetValue(value)
 x:SetReset(standard)
 tc:RegisterEffect(packProtectionHint(x))
end
function s.operation(e,tp)
 local c=e:GetHandler()
 local g=Duel.GetMatchingGroup(function(tc) return tc:IsFaceup() and haslevel(tc) end,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
 for tc in g:Iter() do
  if not tc:IsImmuneToEffect(e) and tc:GetLevel()~=0 then
   register_change(c,tc,EFFECT_ALLOW_NEGATIVE,1)
   register_change(c,tc,EFFECT_CHANGE_LEVEL_FINAL,0)
  end
 end
 -- Snapshot opposing ATK after the Level change, before any ATK reductions.
 local og=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
 local before={}
 for tc in og:Iter() do before[tc]=tc:GetAttack() end
 for tc in og:Iter() do
  if before[tc]>0 and not tc:IsImmuneToEffect(e) then
   register_change(c,tc,EFFECT_UPDATE_ATTACK,-before[tc])
  end
 end
 local total=0
 for tc in og:Iter() do
  if tc:IsFaceup() and tc:IsLocation(LOCATION_MZONE) and not tc:IsImmuneToEffect(e) then
   total=total+math.max(0,before[tc]-tc:GetAttack())
  end
 end
 if total>0 and c:IsFaceup() and c:IsRelateToEffect(e) then
  register_change(c,c,EFFECT_UPDATE_ATTACK,total)
 end
end
