-- Transam Dragon of Zero
local s,id=GetID()
local NAME=CARD_TRANSAMU_RAINAC or CARD_TRANSAM_LINAC or 160446016
local DAWN=190019199
s.listed_names={NAME,DAWN}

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

local function discard(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,nil),REASON_COST)
end

function s.initial_effect(c)
 s.identity(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TODECK)
 e:SetCost(discard)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.matfilter(c)
 return c:IsMonster() and (c:IsAbleToDeck() or c:IsAbleToExtra())
  and (not c:IsLocation(LOCATION_MZONE) or c:IsFaceup())
end
function s.pool(tp)
 return Duel.GetMatchingGroup(aux.NecroValleyFilter(s.matfilter),tp,LOCATION_MZONE|LOCATION_GRAVE,0,nil)
end
function s.fusfilter(c,e,tp,mg)
 return c:IsType(TYPE_FUSION)
  and (c:IsCode(190019818,190019819,190019825) or (c.ListsMaterial and c:ListsMaterial(DAWN)) or (type(c.material)=='table' and (function() for _,v in ipairs(c.material) do if v==DAWN then return true end end return false end)()))
  and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false,POS_FACEUP)
  and c:CheckFusionMaterial(mg,nil,tp)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,s.pool(tp)) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.operation(e,tp)
 local mg=s.pool(tp)
 local fg=Duel.GetMatchingGroup(s.fusfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg)
 if #fg==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local fc=fg:Select(tp,1,1,nil):GetFirst()
 local mat=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp)
 if not mat or #mat==0 or Duel.GetLocationCountFromEx(tp,tp,mat,fc)<=0 then return end
 fc:SetMaterial(mat)
 local n=#mat
 Duel.SendtoDeck(mat,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
 if mat:FilterCount(Card.IsLocation,nil,LOCATION_DECK|LOCATION_EXTRA)~=n then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then fc:CompleteProcedure() end
end
