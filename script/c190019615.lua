-- OuTerverSe Sovereign of Two Eternities (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)

 local n=Effect.CreateEffect(c)
 n:SetType(EFFECT_TYPE_SINGLE)
 n:SetCode(EFFECT_CHANGE_CODE)
 n:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 n:SetRange(LOCATION_GRAVE)
 n:SetValue(160022200)
 c:RegisterEffect(n)

 c:EnableReviveLimit()
 -- The printed names of both materials become OuTerverSe in the GY.
 Fusion.AddProcMix(c,false,true,
  function(tc) return tc:IsCode(160022008) or tc:IsOriginalCode(160022008) end,
  function(tc) return tc:IsCode(160017792) or tc:IsOriginalCode(160017792) end)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCategory(CATEGORY_DESTROY|CATEGORY_ATKCHANGE)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.st,tp,0,LOCATION_ONFIELD,1,nil) end
end

function s.payable(c)
 return c:IsAbleToDeckOrExtraAsCost() and c:IsMonster() and c:IsCode(160022200)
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

function s.st(c)
 return c:IsType(TYPE_SPELL|TYPE_TRAP)
end
function s.operation(e,tp)
 local c=e:GetHandler()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectMatchingCard(tp,s.st,tp,0,LOCATION_ONFIELD,1,2,nil)
 local destroyed=#g>0 and Duel.Destroy(g,REASON_EFFECT)>0
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 local count=Duel.GetMatchingGroup(Card.IsMonster,tp,LOCATION_GRAVE,0,nil):GetClassCount(Card.GetOriginalRace)
 if count>0 then s.temp(c,c,EFFECT_UPDATE_ATTACK,count*300,1) end
 if destroyed then s.temp(c,c,EFFECT_EXTRA_ATTACK,1,1) end
end
