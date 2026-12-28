-- Genesis Dragon — Absolute Zerofinity
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_INDESTRUCTABLE_COUNT then slot=7
 elseif code==EFFECT_CANNOT_TO_DECK then slot=6
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019848,slot))
 return e
end
local CHOSEN=id
local ACTIVE=id+10000000
function s.initial_effect(c)
 c:EnableReviveLimit()
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
 e:SetCode(EFFECT_ALLOW_NEGATIVE)
 c:RegisterEffect(e)
 local lv=e:Clone()
 lv:SetCode(EFFECT_CHANGE_LEVEL_FINAL)
 lv:SetValue(0)
 c:RegisterEffect(lv)
 local b=Effect.CreateEffect(c)
 b:SetType(EFFECT_TYPE_SINGLE)
 b:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 b:SetRange(LOCATION_MZONE)
 b:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
 b:SetValue(function(e,re,r,rp) return (r&REASON_BATTLE)~=0 and 1 or 0 end)
 c:RegisterEffect(packProtectionHint(b))
 local n=Effect.CreateEffect(c)
 n:SetType(EFFECT_TYPE_SINGLE)
 n:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 n:SetRange(LOCATION_MZONE)
 n:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 n:SetValue(1)
 c:RegisterEffect(packProtectionHint(n))
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_FIELD)
 p:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 p:SetRange(LOCATION_MZONE)
 p:SetCode(EFFECT_CANNOT_TO_DECK)
 p:SetTargetRange(1,1)
 p:SetTarget(function(e,tc) return tc==e:GetHandler() end)
 c:RegisterEffect(packProtectionHint(p))
 local a=Effect.CreateEffect(c)
 a:SetDescription(aux.Stringid(id,0))
 a:SetType(EFFECT_TYPE_IGNITION)
 a:SetRange(LOCATION_MZONE)
 a:SetCountLimit(1,id)
 a:SetTarget(s.target)
 a:SetOperation(s.operation)
 c:RegisterEffect(a)
end
function s.zero(c)
 return c:IsMonster() and c:HasLevel() and c:GetLevel()==0
end
function s.canlast(e,tp)
 local c=e:GetHandler()
 return c:IsSummonType(SUMMON_TYPE_SPECIAL) and c:GetTurnID()==Duel.GetTurnCount()
  and Duel.GetFlagEffect(0,ACTIVE)==0
  and Duel.IsExistingMatchingCard(Card.IsMonster,tp,LOCATION_GRAVE,0,1,nil)
  and Duel.IsExistingMatchingCard(Card.IsMonster,tp,0,LOCATION_GRAVE,1,nil)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 local a=Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=5
 local b=s.canlast(e,tp)
 if chk==0 then return a or b end
 local opt
 if a and b then opt=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))+1
 elseif a then opt=1 else opt=2 end
 e:SetLabel(opt)
end
function s.operation(e,tp)
 local c=e:GetHandler()
 if e:GetLabel()==1 then
  if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<5 then return end
  local g=Duel.GetDecktopGroup(tp,5)
  Duel.ConfirmDecktop(tp,5)
  local count=g:FilterCount(s.zero,nil)
  Duel.ShuffleDeck(tp)
  if count>0 and c:IsFaceup() and c:IsRelateToEffect(e) then
   local ae=Effect.CreateEffect(c)
   ae:SetType(EFFECT_TYPE_SINGLE)
   ae:SetCode(EFFECT_EXTRA_ATTACK)
   ae:SetValue(count)
   ae:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
   c:RegisterEffect(ae)
  end
  return
 end
 if not s.canlast(e,tp) then return end
 -- Record original names without moving the chosen monsters.
 local names={}
 for p=0,1 do
  Duel.Hint(HINT_SELECTMSG,p,HINTMSG_SELECT)
  local g=Duel.SelectMatchingCard(p,Card.IsMonster,p,LOCATION_GRAVE,0,1,1,nil)
  local tc=g:GetFirst()
  if not tc then return end
  names[p]=tc:GetOriginalCode()
 end
 Duel.RegisterFlagEffect(0,ACTIVE,0,0,1)
 local protection={}
 for p=0,1 do
  for _,code in ipairs({EFFECT_CANNOT_LOSE_LP,EFFECT_CANNOT_LOSE_DECK,EFFECT_CANNOT_LOSE_EFFECT}) do
   local pe=Effect.GlobalEffect()
   pe:SetType(EFFECT_TYPE_FIELD)
   pe:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
   pe:SetCode(code)
   pe:SetTargetRange(1,0)
   Duel.RegisterEffect(packProtectionHint(pe),p)
   if code==EFFECT_CANNOT_LOSE_EFFECT then protection[p]=pe end
  end

 end
 -- Permanent protection is installed before setting LP to zero.
 Duel.SetLP(0,0)
 Duel.SetLP(1,0)
 local winner=Effect.GlobalEffect()
 winner:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 winner:SetCode(EVENT_BATTLED)
 winner:SetOperation(function(ge,gtp,geg,gep,gev,gre,gr,grp)
  local at=Duel.GetAttacker()
  if not at or Duel.GetAttackTarget()~=nil then return end
  local p=at:GetControler()
  if at:GetOriginalCode()~=names[p] then return end
  -- Release alternate-win guards for both players; leave LP/deck guards.
  -- Duel.Win may check the winner or loser depending on core build.
  for i=0,1 do if protection[i] then protection[i]:Reset() end end
  Duel.Win(p,0x56)
  ge:Reset()
 end)
 Duel.RegisterEffect(winner,0)
end
