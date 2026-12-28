local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCost(Cost.PayLP(1/2))
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.mat(c)
 return c:IsType(TYPE_MONSTER) and c:GetLevel()>0 and c:IsAbleToGrave() and (not c:IsLocation(LOCATION_MZONE) or c:IsFaceup())
end
function s.levels(c)
 local l=c:GetLevel()
 if c:IsCode(190019646,190019017) and l~=10 then return {l,10} end
 return {l}
end
function s.pool(tp)
 local g=Duel.GetMatchingGroup(s.mat,tp,LOCATION_HAND|LOCATION_MZONE,0,nil)
 local a={} local c=g:GetFirst()
 while c do a[#a+1]=c c=g:GetNext() end
 return a
end
function s.search(a,i,chosen,sum,minimum,field,tp,lv)
 if sum>=lv then return sum-minimum<lv and (field or Duel.GetLocationCount(tp,LOCATION_MZONE)>0) end
 for j=i,#a do
  local c=a[j]
  for _,l in ipairs(s.levels(c)) do
   chosen[#chosen+1]=c
   if s.search(a,j+1,chosen,sum+l,math.min(minimum,l),field or c:IsLocation(LOCATION_MZONE),tp,lv) then return true end
   chosen[#chosen]=nil
  end
 end
 return false
end
function s.f(c,e,tp,a)
 local galaxy=0x80000000 -- Galaxy race in the supplied Rush Duel CDBs
 if not c:IsType(TYPE_RITUAL) or not c:IsAttribute(ATTRIBUTE_DARK) or not (c:IsRace(RACE_WARRIOR) or c:IsRace(galaxy)) then return false end
 return c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,false) and s.search(a,1,{},0,999,false,tp,c:GetLevel())
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.f,tp,LOCATION_EXTRA,0,1,nil,e,tp,s.pool(tp)) end
end
function s.operation(e,tp)
 local a=s.pool(tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local rc=Duel.SelectMatchingCard(tp,s.f,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,a):GetFirst()
 if not rc then return end
 local mat=Group.CreateGroup()
 local sum,minimum,field=0,999,false
 while sum<rc:GetLevel() do
  local options=Group.CreateGroup() local choices={}
  for j,c in ipairs(a) do
   local rest={} for k,x in ipairs(a) do if k~=j then rest[#rest+1]=x end end
   for _,l in ipairs(s.levels(c)) do
    if s.search(rest,1,{},sum+l,math.min(minimum,l),field or c:IsLocation(LOCATION_MZONE),tp,rc:GetLevel()) then
     options:AddCard(c) choices[c]=choices[c] or {} table.insert(choices[c],l)
    end
   end
  end
  if #options==0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
  local c=options:Select(tp,1,1,nil):GetFirst() if not c then return end
  local ls=choices[c] local l=ls[1]
  if #ls>1 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then l=ls[2] end
  sum=sum+l minimum=math.min(minimum,l) field=field or c:IsLocation(LOCATION_MZONE)
  mat:AddCard(c) for j,x in ipairs(a) do if x==c then table.remove(a,j) break end end
 end
 rc:SetMaterial(mat)
 if Duel.SendtoGrave(mat,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)==#mat and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
  if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,false,POS_FACEUP)>0 then rc:CompleteProcedure() end
 end
end
