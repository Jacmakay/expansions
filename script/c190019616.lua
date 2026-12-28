-- OuTerverSe Monarch of the Final Horizon (Rush Duel)
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019616,slot))
 return e
end
function s.initial_effect(c)

 local n=Effect.CreateEffect(c)
 n:SetType(EFFECT_TYPE_SINGLE)
 n:SetCode(EFFECT_CHANGE_CODE)
 n:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 n:SetRange(LOCATION_GRAVE)
 n:SetValue(160022200)
 c:RegisterEffect(n)

 c:EnableReviveLimit()
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_SINGLE)
 p:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 p:SetRange(LOCATION_MZONE)
 p:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 p:SetValue(aux.indoval)
 c:RegisterEffect(packProtectionHint(p))

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TODECK)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.revive,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,e,tp) end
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

function s.revive(c,e,tp)
 return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.operation(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,s.revive,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil,e,tp)
 if #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0
  and Duel.IsExistingMatchingCard(s.back,tp,0,LOCATION_ONFIELD,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.BreakEffect()
  s.shuffle(tp,1)
 end
end
