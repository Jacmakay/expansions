-- The Arrival Cyberse @Ignister - Overlimit
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_IMMUNE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019712,slot))
 return e
end
local ARRIVAL=11738489
s.listed_names={ARRIVAL,190019715}
s.listed_series={0x135}
local attrs={ATTRIBUTE_EARTH,ATTRIBUTE_WATER,ATTRIBUTE_FIRE,ATTRIBUTE_WIND,ATTRIBUTE_LIGHT,ATTRIBUTE_DARK,ATTRIBUTE_DIVINE}
function s.initial_effect(c)
 c:EnableReviveLimit()
 Link.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsRace,RACE_CYBERSE),3,7,s.lcheck)
 -- Alternative Link Summon using the original Arrival alone.
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_FIELD)
 p:SetCode(EFFECT_SPSUMMON_PROC)
 p:SetProperty(EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_IGNORE_IMMUNE)
 p:SetRange(LOCATION_EXTRA)
 p:SetValue(SUMMON_TYPE_LINK)
 p:SetCondition(s.altcon)
 p:SetTarget(s.alttg)
 p:SetOperation(s.altop)
 c:RegisterEffect(p)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
 e:SetCode(EVENT_SPSUMMON_SUCCESS)
 e:SetOperation(s.baseatk)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_IMMUNE_EFFECT)
 e1:SetValue(function(e,re) return re:GetOwner()~=e:GetHandler() end)
 c:RegisterEffect(packProtectionHint(e1))
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_REMOVE)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1)
 e2:SetTarget(s.rmtg)
 e2:SetOperation(s.rmop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e3:SetProperty(EFFECT_FLAG_DELAY)
 e3:SetCode(EVENT_LEAVE_FIELD)
 e3:SetCondition(s.revcon)
 e3:SetTarget(s.revtg)
 e3:SetOperation(s.revop)
 c:RegisterEffect(e3)
end
-- Assign one distinct Attribute per material; Genesis is a wildcard.
function s.lcheck(g,lc,sumtype,tp)
 local masks={}
 for tc in aux.Next(g) do
  masks[#masks+1]=(tc:IsCode(190019715) and not tc:IsDisabled()) and 0x7f or tc:GetAttribute(lc,sumtype,tp)
 end
 local function assign(i,used)
  if i>#masks then return true end
  for _,a in ipairs(attrs) do
   if (masks[i]&a)~=0 and (used&a)==0 and assign(i+1,used|a) then return true end
  end
  return false
 end
 return assign(1,0)
end
function s.altfilter(tc,c,tp)
 return tc:IsLocation(LOCATION_MZONE) and tc:IsControler(tp) and tc:IsFaceup() and tc:IsCode(ARRIVAL) and tc:IsCanBeLinkMaterial(c,tp)
  and Duel.GetLocationCountFromEx(tp,tp,tc,c)>0
end
function s.altpool(c,tp,must,g,min,max)
 if (min and min>1) or (max and max>0 and max<1) then return Group.CreateGroup() end
 local pool=g or Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
 local eligible=pool:Filter(s.altfilter,nil,c,tp)
 if not must then return eligible end
 if #must>1 then return Group.CreateGroup() end
 if #must==1 then return eligible:Filter(function(tc) return must:IsContains(tc) end,nil) end
 return eligible
end
function s.altcon(e,c,must,g,min,max)
 if c==nil then return true end
 return #s.altpool(c,c:GetControler(),must,g,min,max)>0
end
function s.alttg(e,tp,eg,ep,ev,re,r,rp,chk,c,must,g,min,max)
 local eligible=s.altpool(c,tp,must,g,min,max)
 if #eligible==0 then return false end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_LMATERIAL)
 local sg=eligible:Select(tp,1,1,nil)
 if #sg==0 then return false end
 sg:KeepAlive()
 e:SetLabelObject(sg)
 return true
end
function s.altop(e,tp,eg,ep,ev,re,r,rp,c)
 local g=e:GetLabelObject()
 c:SetMaterial(g)
 Duel.SendtoGrave(g,REASON_MATERIAL|REASON_LINK)
 g:DeleteGroup()
end
function s.baseatk(e,tp)
 local c=e:GetHandler()
 if not c:IsSummonType(SUMMON_TYPE_LINK) or #c:GetMaterial()<5 then return end
 local x=Effect.CreateEffect(c)
 x:SetType(EFFECT_TYPE_SINGLE)
 x:SetCode(EFFECT_SET_BASE_ATTACK)
 x:SetValue(8000)
 x:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(x)
end
function s.count(c)
 local mask=0
 for tc in aux.Next(c:GetLinkedGroup()) do
  if tc:IsFaceup() then mask=mask|tc:GetAttribute() end
 end
 local n=0
 for _,a in ipairs(attrs) do if (mask&a)~=0 then n=n+1 end end
 return n
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.count(e:GetHandler())>0 and Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.rmop(e,tp)
 local n=s.count(e:GetHandler())
 if n==0 then return end
 local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,nil)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local sg=g:Select(tp,1,math.min(n,#g),nil)
 Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
end
function s.revcon(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 return c:GetPreviousControler()==c:GetOwner() and c:IsPreviousLocation(LOCATION_MZONE)
  and ((c:IsReason(REASON_EFFECT) and rp==1-c:GetOwner()) or c:IsReason(REASON_BATTLE))
end
function s.revfilter(c,e,tp)
 return c:IsCode(ARRIVAL) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.revtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.revfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.revop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,s.revfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp):GetFirst()
 if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
  local x=Effect.CreateEffect(e:GetHandler())
  x:SetType(EFFECT_TYPE_SINGLE)
  x:SetCode(EFFECT_SET_ATTACK_FINAL)
  x:SetValue(6000)
  x:SetReset(RESET_EVENT|RESETS_STANDARD)
  tc:RegisterEffect(x)
 end
end
