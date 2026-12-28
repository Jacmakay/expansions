-- Sombre Terminal World's Chosen
local s,id=GetID()
local DAWN=190019199
s.listed_names={DAWN}
local function zero(c)
 return c:IsMonster() and not c:IsType(TYPE_XYZ|TYPE_LINK) and c:GetLevel()==0
end
function s.initial_effect(c)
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
 e2:SetCode(EFFECT_SUMMON_PROC)
 e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e2:SetCondition(s.trcon)
 e2:SetOperation(s.trop)
 e2:SetValue(SUMMON_TYPE_TRIBUTE)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetDescription(aux.Stringid(id,9))
 e3:SetRange(LOCATION_MZONE)
 e3:SetCountLimit(1)
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TODECK)
 e3:SetCost(s.cost)
 e3:SetTarget(s.target)
 e3:SetOperation(s.operation)
 c:RegisterEffect(e3)
end
function s.trfilter(c)
 return c:IsFaceup() and (zero(c) or (c:IsAttribute(ATTRIBUTE_LIGHT|ATTRIBUTE_DARK) and c:IsLevelAbove(7)))
end
function s.trgroup(c)
 return Duel.GetTributeGroup(c):Filter(s.trfilter,nil)
end
function s.trcon(e,c,minc,zone,relzone,exeff)
 if c==nil then return true end
 return minc<=1 and Duel.CheckTribute(c,1,1,s.trgroup(c),c:GetControler(),zone or 0xff)
end
function s.trop(e,tp,eg,ep,ev,re,r,rp,c,minc,zone,relzone,exeff)
 local g=Duel.SelectTribute(tp,c,1,1,s.trgroup(c),tp,zone or 0xff)
 if g and #g>0 then
  c:SetMaterial(g)
  Duel.Release(g,REASON_SUMMON|REASON_MATERIAL)
 end
end
function s.recycle(c)
 return c:IsAbleToDeckOrExtraAsCost()
end
function s.spfilter(c,e,tp)
 return zero(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.available(e,tp)
 return Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,nil,e,tp)
end
function s.costgroup(tp)
 return Duel.GetMatchingGroup(s.recycle,tp,LOCATION_GRAVE,0,nil)
end
-- Leave at least one legal revival target after paying the cost.
function s.costcheck(e,tp,rg)
 return function(g)
  return #(rg-g)>0
 end
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local cg=s.costgroup(tp)
 local rg=s.available(e,tp)
 local check=s.costcheck(e,tp,rg)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and aux.SelectUnselectGroup(cg,e,tp,3,3,check,0) end
 local g=aux.SelectUnselectGroup(cg,e,tp,3,3,check,1,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and #s.available(e,tp)>0 end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.stfilter(c)
 return c:IsSpellTrap() and c:IsAbleToDeck()
end
function s.operation(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 local g=s.available(e,tp)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=g:Select(tp,1,1,nil):GetFirst()
 if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
 if not (tc:IsCode(DAWN) or tc:IsType(TYPE_FUSION)) then return end
 local sg=Duel.GetMatchingGroup(s.stfilter,tp,0,LOCATION_ONFIELD,nil)
 if #sg==0 or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(sg:Select(tp,1,1,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
