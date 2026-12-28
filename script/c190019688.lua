-- Saber, The Lion King
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_CANNOT_TO_HAND then slot=7
 elseif code==EFFECT_CANNOT_TO_DECK then slot=6
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019688,slot))
 return e
end
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,190019680,190019687)
 Fusion.AddUnionFusionProc(c)
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_SINGLE)
 p:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 p:SetRange(LOCATION_MZONE)
 p:SetCondition(s.equipped)
 p:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 p:SetValue(function(e,re,rp) return rp==1-e:GetHandlerPlayer() end)
 c:RegisterEffect(packProtectionHint(p))
 for _,code in ipairs({EFFECT_CANNOT_TO_HAND,EFFECT_CANNOT_TO_DECK}) do
  local r=p:Clone()
  r:SetCode(code)
  r:SetValue(function(e,tc,rp,reason,re)
   return rp==1-e:GetHandlerPlayer() and (reason&REASON_EFFECT)~=0
  end)
  c:RegisterEffect(packProtectionHint(r))
 end
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.equipped(e)
 return e:GetHandler():GetEquipGroup():IsExists(function(tc)
  return tc:IsOriginalType(TYPE_UNION) or (tc:IsSpell() and tc:IsType(TYPE_EQUIP))
 end,1,nil)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end
function s.union(tc)
 return tc:IsMonster() and tc:IsType(TYPE_UNION) and not tc:IsForbidden()
end
function s.buff(c,code,value,turns)
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE)
 a:SetCode(code)
 a:SetValue(value)
 a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,turns)
 c:RegisterEffect(packProtectionHint(a))
end
function s.op(e,tp)
 local c=e:GetHandler()
 local live=c:IsFaceup() and c:IsRelateToEffect(e)
 local cards=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,nil)
 local unions=Duel.GetMatchingGroup(s.union,tp,LOCATION_GRAVE,0,nil)
 local n=math.min(2,Duel.GetLocationCount(tp,LOCATION_SZONE),#unions)
 if not live and #cards==0 then return end
 local op=Duel.SelectEffect(tp,{#cards>0,aux.Stringid(id,0)},
  {live and n>0,aux.Stringid(id,1)},{live,aux.Stringid(id,2)})
 if op==1 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
  Duel.SendtoDeck(cards:Select(tp,1,2,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 elseif op==2 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
  local sg=unions:Select(tp,1,n,nil)
  for tc in aux.Next(sg) do
   if Duel.Equip(tp,tc,c,true,true) then
    -- Reuse the equipped Rush Union's native equip-effect initializer.
    local mt=tc:GetMetatable()
    if mt and type(mt.eqeffect)=="function" then
     mt.eqeffect(tc,c)
    end
    local lim=Effect.CreateEffect(c)
    lim:SetType(EFFECT_TYPE_SINGLE)
    lim:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
    lim:SetCode(EFFECT_EQUIP_LIMIT)
    lim:SetValue(function(_,target) return target==c end)
    lim:SetReset(RESET_EVENT|RESETS_STANDARD)
    tc:RegisterEffect(lim)
    local us=Effect.CreateEffect(tc)
    us:SetType(EFFECT_TYPE_SINGLE)
    us:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
    us:SetCode(EFFECT_UNION_STATUS)
    us:SetReset(RESET_EVENT|RESETS_STANDARD)
    tc:RegisterEffect(us)
   end
  end
  Duel.EquipComplete()
 elseif op==3 then
  s.buff(c,EFFECT_UPDATE_ATTACK,2000,2)
  s.buff(c,EFFECT_ATTACK_ALL,1,1)
  s.buff(c,EFFECT_PIERCE,1,1)
 end
end
