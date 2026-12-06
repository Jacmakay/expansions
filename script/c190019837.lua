-- Edo Azamina Erysichthon Murcielago
local s,id=GetID()
local function ownmaterial(c,e,tp)
 return c:IsControler(tp) and (c:IsLocation(LOCATION_HAND) or c:IsLocation(LOCATION_MZONE))
end
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.pool(e,tp,exclude)
 local mg=Duel.GetRitualMaterial(tp)
 mg:Match(ownmaterial,exclude,e,tp)
 return mg
end
function s.available(c,e,tp,mg,credit,prior)
 if not c:IsOriginalType(TYPE_RITUAL) or not c:IsMonster() or not c:IsRace(RACE_FIEND) or not c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true,POS_FACEUP) then return false end
 local g=mg:Filter(Card.IsCanBeRitualMaterial,c,c)
 local lv=c:GetLevel()-credit
 local function ok(sg)
  local zones=sg:Clone()
  if prior and prior:IsLocation(LOCATION_MZONE) then zones:AddCard(prior) end
  return sg:GetSum(Card.GetLevel)>=lv and Duel.GetLocationCountFromEx(tp,tp,zones,c)>0
 end
 if lv<=0 then return ok(Group.CreateGroup()) end
 if #g==0 then return false end
 return aux.SelectUnselectGroup(g,e,tp,1,#g,ok,0)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then
  return c:IsAbleToGraveAsCost() and Duel.IsExistingMatchingCard(s.available,tp,LOCATION_EXTRA,0,1,nil,e,tp,s.pool(e,tp,c),c:GetLevel(),c)
 end
 e:SetLabel(c:GetLevel())
 Duel.SendtoGrave(c,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.operation(e,tp)
 local c=e:GetHandler()
 local credit=e:GetLabel()
 local mg=s.pool(e,tp,c)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local rg=Duel.SelectMatchingCard(tp,s.available,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,mg,credit,nil)
 local rc=rg:GetFirst()
 if not rc then return end
 local lv=rc:GetLevel()-credit
 local mat=Group.CreateGroup()
 if lv>0 then
  local g=mg:Filter(Card.IsCanBeRitualMaterial,rc,rc)
  local function ok(sg) return sg:GetSum(Card.GetLevel)>=lv and Duel.GetLocationCountFromEx(tp,tp,sg,rc)>0 end
  mat=aux.SelectUnselectGroup(g,e,tp,1,#g,ok,1,tp,HINTMSG_RELEASE)
  if #mat==0 then return end
 end
 local full=mat:Clone()
 full:AddCard(c)
 rc:SetMaterial(full)
 if #mat>0 then Duel.ReleaseRitualMaterial(mat) end
 Duel.BreakEffect()
 if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then rc:CompleteProcedure() end
end
