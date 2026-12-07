-- Ichigo of Zero Destruction
local s,id=GetID()
local NAME=190019100
local FZERO=190019175
local TRAP=190019820
s.listed_names={NAME,FZERO,TRAP}

local function zero(c)
 return c:IsMonster() and not c:IsType(TYPE_XYZ|TYPE_LINK) and c:GetLevel()==0
end
function s.trfilter(c)
 return c:IsFaceup() and (zero(c) or c:IsCode(NAME))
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
function s.identity(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(EFFECT_ALLOW_NEGATIVE)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e:SetValue(1)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_CHANGE_LEVEL)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
 e1:SetValue(0)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_CHANGE_CODE)
 e2:SetValue(NAME)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE)
 e3:SetCode(EFFECT_SUMMON_PROC)
 e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e3:SetCondition(s.trcon)
 e3:SetOperation(s.trop)
 e3:SetValue(SUMMON_TYPE_TRIBUTE)
 c:RegisterEffect(e3)
end

function s.initial_effect(c)
 s.identity(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.spfilter(c,e,tp)
 return zero(c) and not c:IsOriginalCode(id) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.addfilter(c)
 return c:IsCode(FZERO,TRAP) and c:IsAbleToHand()
end
function s.handcandidate(c,e,tp)
 return c:IsAbleToGraveAsCost() and not c:IsOriginalCode(id)
  and (zero(c) or c:IsOriginalCode(190019827))
  and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.hasgy(e,tp)
 return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local f=s.hasgy(e,tp) and Card.IsAbleToGraveAsCost or function(c) return s.handcandidate(c,e,tp) end
 if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,f,tp,LOCATION_HAND,0,1,1,nil),REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and (s.hasgy(e,tp) or Duel.IsExistingMatchingCard(s.handcandidate,tp,LOCATION_HAND,0,1,nil,e,tp)) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.operation(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 if #g==0 or Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)==0 then return end
 if not Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.addfilter),tp,LOCATION_GRAVE,0,1,nil) or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local hg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.addfilter),tp,LOCATION_GRAVE,0,1,1,nil)
 if #hg>0 and Duel.SendtoHand(hg,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,hg) end
end
