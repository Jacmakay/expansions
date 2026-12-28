-- Quintet Magician — Authority of Absolution (Rush Duel)
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019600,slot))
 return e
end
function s.initial_effect(c)

 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,true,190019602,s.high)
 local m=Effect.CreateEffect(c)
 m:SetType(EFFECT_TYPE_SINGLE)
 m:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 m:SetRange(LOCATION_MZONE)
 m:SetCode(EFFECT_CANNOT_BE_MATERIAL)
 m:SetValue(function(e,fc,sumtype,tp)
  return sumtype==SUMMON_TYPE_FUSION and tp==1-e:GetHandlerPlayer()
 end)
 c:RegisterEffect(m)

 for _,code in ipairs({EFFECT_UNRELEASABLE_SUM,EFFECT_UNRELEASABLE_NONSUM,EFFECT_INDESTRUCTABLE_EFFECT}) do
  local p=Effect.CreateEffect(c)
  p:SetType(EFFECT_TYPE_SINGLE)
  p:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
  p:SetRange(LOCATION_MZONE)
  p:SetCode(code)
  p:SetValue(code==EFFECT_INDESTRUCTABLE_EFFECT and function(e,re,rp) return rp==1-e:GetHandlerPlayer() end or 1)
  c:RegisterEffect(packProtectionHint(p))
 end

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCategory(CATEGORY_DESTROY|CATEGORY_SPECIAL_SUMMON|CATEGORY_TODECK|CATEGORY_TOHAND|CATEGORY_DRAW|CATEGORY_ATKCHANGE)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.payment(c)
 return ((c:IsMonster() and c:IsRace(RACE_SPELLCASTER)) or c:IsType(TYPE_SPELL)) and c:IsAbleToDeckOrExtraAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.payment,tp,LOCATION_GRAVE,0,5,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.payment,tp,LOCATION_GRAVE,0,5,5,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.revive(c,e,tp)
 return c:IsRace(RACE_SPELLCASTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.summon(e,tp,limit)
 local n=math.min(limit,Duel.GetLocationCount(tp,LOCATION_MZONE))
 if n<=0 then return end
 if Duel.IsPlayerAffectedByEffect(tp,59822133) then n=1 end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,s.revive,tp,LOCATION_GRAVE,0,1,n,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end

function s.temp(c,source,code,value,turns)
 local ef=Effect.CreateEffect(source)
 ef:SetType(EFFECT_TYPE_SINGLE)
 ef:SetCode(code)
 ef:SetValue(value)
 ef:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,turns)
 c:RegisterEffect(packProtectionHint(ef))
end

function s.high(c)
 return c:IsRace(RACE_SPELLCASTER) and c:IsLevelAbove(8)
end
function s.spell(c)
 return c:IsType(TYPE_SPELL) and c:IsAbleToHand()
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
end

function s.operation(e,tp)
 local c=e:GetHandler()
 local a=Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0
 local b=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.revive,tp,LOCATION_GRAVE,0,1,nil,e,tp)
 local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD|LOCATION_GRAVE,nil)
 local h=Duel.GetMatchingGroup(s.spell,tp,LOCATION_GRAVE,0,nil)
 local d=#h>0 and Duel.IsPlayerCanDraw(tp,1)
 local f=c:IsFaceup() and c:IsRelateToEffect(e)
 if not (a or b or #g>0 or d or f) then return end
 local op=Duel.SelectEffect(tp,{a,aux.Stringid(id,0)},{b,aux.Stringid(id,1)},
  {#g>0,aux.Stringid(id,2)},{d,aux.Stringid(id,3)},{f,aux.Stringid(id,4)})
 if op==1 then Duel.Destroy(Duel.GetFieldGroup(tp,0,LOCATION_ONFIELD),REASON_EFFECT)
 elseif op==2 then s.summon(e,tp,2)
 elseif op==3 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
  Duel.SendtoDeck(g:Select(tp,1,3,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 elseif op==4 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local tc=h:Select(tp,1,1,nil):GetFirst()
  if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then
   Duel.ConfirmCards(1-tp,tc)
   Duel.BreakEffect()
   Duel.Draw(tp,1,REASON_EFFECT)
  end
 elseif op==5 then
  s.temp(c,c,EFFECT_UPDATE_ATTACK,2500,2)
  s.temp(c,c,EFFECT_EXTRA_ATTACK_MONSTER,1,1)
  s.temp(c,c,EFFECT_PIERCE,1,1)
 end
end
