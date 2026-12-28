-- Monkey D. Luffy - Gear Fifth Sage Mode
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,false,190019121,s.material)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_POSITION)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)

end
s.listed_names={190019121}

function s.material(c,fc,sumtype,tp,sub,mg,sg,contact)
 return c:IsRace(RACE_SPELLCASTER,fc,sumtype,tp)
end

function s.recycle(c)
 return c:IsRace(RACE_WARRIOR) and c:IsAbleToDeckAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.recycle,tp,LOCATION_GRAVE,0,2,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.recycle,tp,LOCATION_GRAVE,0,2,2,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.apply(c,source,code,value)
 local e=Effect.CreateEffect(source)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(code)
 e:SetValue(value)
 e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(e)
end

function s.posfilter(c)
 return c:IsFaceup() and c:IsAttackPos() and c:IsCanChangePositionByEffect()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetPossibleOperationInfo(0,CATEGORY_POSITION,nil,1,1-tp,LOCATION_MZONE)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local g=Duel.GetMatchingGroup(s.posfilter,tp,0,LOCATION_MZONE,nil)
 if #g>0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
  local sg=g:Select(tp,0,2,nil)
  if #sg>0 and Duel.ChangePosition(sg,POS_FACEUP_DEFENSE)>0 then
   local og=Duel.GetOperatedGroup():Filter(function(tc) return tc:IsFaceup() and tc:IsDefensePos() end,nil)
   for tc in aux.Next(og) do s.apply(tc,c,EFFECT_SET_DEFENSE_FINAL,0) end
  end
 end
 if c:IsRelateToEffect(e) and c:IsFaceup() then
  s.apply(c,c,EFFECT_PIERCE,1)
  s.apply(c,c,EFFECT_EXTRA_ATTACK_MONSTER,1)
 end
end
