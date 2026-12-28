-- Wish of OuTerverSe — Emperor of Unwritten Realities (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)

 local n=Effect.CreateEffect(c)
 n:SetType(EFFECT_TYPE_SINGLE)
 n:SetCode(EFFECT_CHANGE_CODE)
 n:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 n:SetRange(LOCATION_GRAVE)
 n:SetValue(160022200)
 c:RegisterEffect(n)

 Maximum.AddProcedure(c,nil,function(tc) return tc:IsOriginalCode(190019619) end,
  function(tc) return tc:IsOriginalCode(190019621) end)
 c:AddMaximumAtkHandler()
 local race=Effect.CreateEffect(c)
 race:SetType(EFFECT_TYPE_SINGLE)
 race:SetCode(EFFECT_CHANGE_RACE)
 race:SetCondition(Maximum.centerCon)
 race:SetValue(RACE_GALAXY)
 c:RegisterEffect(race)
 local loss=Effect.CreateEffect(c)
 loss:SetType(EFFECT_TYPE_FIELD)
 loss:SetRange(LOCATION_MZONE)
 loss:SetCode(EFFECT_UPDATE_ATTACK)
 loss:SetTargetRange(0,LOCATION_MZONE)
 loss:SetCondition(Maximum.centerCon)
 loss:SetTarget(function(_,tc) return tc:IsFaceup() and tc:IsNotMaximumModeSide() and not tc:IsRace(RACE_GALAXY) end)
 loss:SetValue(-4000)
 c:RegisterEffect(loss)
 local pierce=Effect.CreateEffect(c)
 pierce:SetType(EFFECT_TYPE_SINGLE)
 pierce:SetCode(EFFECT_PIERCE)
 pierce:SetCondition(Maximum.centerCon)
 c:RegisterEffect(pierce)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCategory(CATEGORY_ATKCHANGE|CATEGORY_DESTROY)
 e:SetCondition(Maximum.centerCon)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
end

function s.payable(c)
 return c:IsAbleToDeckOrExtraAsCost() and c:IsMonster()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.payable,tp,LOCATION_GRAVE,0,nil)
 local check=aux.dpcheck(Card.GetOriginalRace)
 if chk==0 then return aux.SelectUnselectGroup(g,e,tp,3,3,check,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,3,3,check,1,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.temp(c,src,code,v,n)
 local x=Effect.CreateEffect(src)
 x:SetType(EFFECT_TYPE_SINGLE)
 x:SetCode(code)
 x:SetValue(v)
 x:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,n)
 c:RegisterEffect(x)
end

s.MaximumAttack=5000
function s.enemy(c)
 return c:IsNotMaximumModeSide()
end
function s.operation(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsMaximumModeCenter() then return end
 s.temp(c,c,EFFECT_UPDATE_ATTACK,2000,2)
 if Duel.IsExistingMatchingCard(s.enemy,tp,0,LOCATION_ONFIELD,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local g=Duel.SelectMatchingCard(tp,s.enemy,tp,0,LOCATION_ONFIELD,1,2,nil)
  Duel.Destroy(g:AddMaximumCheck(),REASON_EFFECT)
 end
end
