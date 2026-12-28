-- Wish of OuTerverSe — Emperor of Unwritten Realities [R] (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)

 local n=Effect.CreateEffect(c)
 n:SetType(EFFECT_TYPE_SINGLE)
 n:SetCode(EFFECT_CHANGE_CODE)
 n:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 n:SetRange(LOCATION_GRAVE)
 n:SetValue(160022200)
 c:RegisterEffect(n)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCategory(CATEGORY_TODECK)
 e:SetCondition(function(e) return e:GetHandler():IsMaximumMode() end)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 c:AddSideMaximumHandler(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.back,tp,0,LOCATION_ONFIELD,1,nil) end
end

function s.payable(c)
 return c:IsAbleToDeckOrExtraAsCost() and c:IsMonster() and c:IsCode(160022200)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.payable,tp,LOCATION_GRAVE,0,nil)
 local check=nil
 if chk==0 then return aux.SelectUnselectGroup(g,e,tp,2,2,check,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,2,2,check,1,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.back(c)
 return c:IsNotMaximumModeSide() and c:IsAbleToDeck()
end
function s.shuffle(tp,n)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.back,tp,0,LOCATION_ONFIELD,1,n,nil)
 if #g==0 then return false end
 return Duel.SendtoDeck(g:AddMaximumCheck(),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0
end

function s.temp(c,src,code,v,n)
 local x=Effect.CreateEffect(src)
 x:SetType(EFFECT_TYPE_SINGLE)
 x:SetCode(code)
 x:SetValue(v)
 x:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,n)
 c:RegisterEffect(x)
end

s.MaximumSide="Right"
function s.operation(e,tp)
 local c=e:GetHandler()
 if s.shuffle(tp,2) and c:IsRelateToEffect(e) and c:IsMaximumModeCenter() then
  s.temp(c,c,EFFECT_EXTRA_ATTACK,1,1)
 end
end
