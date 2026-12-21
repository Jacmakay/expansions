local s,id=GetID()
local BOTON=160208031
local TUBARDICHE=160208025
local BALLET=160208033
function s.initial_effect(c)
 if BALLET~=0 then local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_CHANGE_CODE) a:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CANNOT_DISABLE) a:SetRange(LOCATION_GRAVE) a:SetValue(BALLET) c:RegisterEffect(a) end
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_ACTIVATE) e:SetCode(EVENT_FREE_CHAIN) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)
end

function s.wind(c) return c:IsAttribute(ATTRIBUTE_WIND) and c:IsRace(RACE_WARRIOR) and c:IsMonster() end

function s.mat(c) return s.wind(c) and c:IsAbleToGrave() and c:GetLevel()>0 and (not c:IsLocation(LOCATION_MZONE) or c:IsFaceup()) end
function s.pool(tp) return Duel.GetMatchingGroup(s.mat,tp,LOCATION_HAND|LOCATION_MZONE,0,nil) end
function s.search(g,lv,sum,field,tp,minlv)
 if sum>=lv then
  return sum-minlv<lv and (field or Duel.GetLocationCount(tp,LOCATION_MZONE)>0)
 end
 for c in aux.Next(g) do
  local rest=g:Clone() rest:RemoveCard(c)
  local cl=c:GetLevel()
  if s.search(rest,lv,sum+cl,field or c:IsLocation(LOCATION_MZONE),tp,math.min(minlv,cl)) then return true end
 end
 return false
end
function s.rf(c,e,tp,mg) return s.wind(c) and c:IsType(TYPE_RITUAL) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,false,POS_FACEUP) and s.search(mg,c:GetLevel(),0,false,tp,math.huge) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.rf,tp,LOCATION_EXTRA,0,1,nil,e,tp,s.pool(tp)) end end
function s.op(e,tp)
 local mg=s.pool(tp)
 local rc=Duel.SelectMatchingCard(tp,s.rf,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,mg):GetFirst() if not rc then return end
 local g=Group.CreateGroup() local sum=0 local field=false local minlv=math.huge
 while sum<rc:GetLevel() do
  local opts=Group.CreateGroup()
  for c in aux.Next(mg) do local rest=mg:Clone() rest:RemoveCard(c) if s.search(rest,rc:GetLevel(),sum+c:GetLevel(),field or c:IsLocation(LOCATION_MZONE),tp,math.min(minlv,c:GetLevel())) then opts:AddCard(c) end end
  if #opts==0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
  local c=opts:Select(tp,1,1,nil):GetFirst() if not c then return end
  g:AddCard(c) mg:RemoveCard(c) sum=sum+c:GetLevel() minlv=math.min(minlv,c:GetLevel()) field=field or c:IsLocation(LOCATION_MZONE)
 end
 if sum<rc:GetLevel() or sum-minlv>=rc:GetLevel() then return end
 local fusion=g:IsExists(Card.IsType,1,nil,TYPE_FUSION) rc:SetMaterial(g)
 if Duel.SendtoGrave(g,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)==#g and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,false,POS_FACEUP)>0 then rc:CompleteProcedure() if fusion and Duel.IsPlayerCanDraw(tp,1) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then Duel.Draw(tp,1,REASON_EFFECT) end end
end
