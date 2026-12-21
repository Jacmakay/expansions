-- Maximum Rejoin (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
-- MaximumSet is the center's registered pair of material predicates.
-- Read the printed script even when the current GY name is OuTerverSe.
function s.piece(c,e,tp)
 return c:IsType(TYPE_MAXIMUM) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_MAXIMUM,tp,false,false,POS_FACEUP_ATTACK)
end
function s.match(c,center,index)
 if center:IsOriginalCode(160216059) then return c:IsOriginalCode(index==1 and 160216058 or 160216060) end
 return center:GetMetatable(false).MaximumSet[index](c)
end
function s.left(c,center,g)
 return s.match(c,center,1) and g:IsExists(s.match,1,c,center,2)
end
function s.center(c,g)
 local mt=c:GetMetatable(false)
 if not mt or not mt.MaximumSet or #mt.MaximumSet~=2 then return false end
 local pool=g:Clone()
 pool:RemoveCard(c)
 return pool:IsExists(s.left,1,nil,c,pool)
end
function s.room(tp)
 return Duel.GetMZoneCount(tp,Duel.GetFieldGroup(tp,LOCATION_MZONE,0))>=3
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  local g=Duel.GetMatchingGroup(s.piece,tp,LOCATION_GRAVE,0,nil,e,tp)
  return #g>=3 and s.room(tp) and g:IsExists(s.center,1,nil,g)
 end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,3,tp,LOCATION_GRAVE)
end
function s.operation(e,tp)
 local g=Duel.GetMatchingGroup(s.piece,tp,LOCATION_GRAVE,0,nil,e,tp)
 if not s.room(tp) or not g:IsExists(s.center,1,nil,g) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local c=g:FilterSelect(tp,s.center,1,1,nil,g):GetFirst()
 g:RemoveCard(c)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local l=g:FilterSelect(tp,s.left,1,1,nil,c,g):GetFirst()
 g:RemoveCard(l)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local r=g:FilterSelect(tp,s.match,1,1,nil,c,2):GetFirst()
 local old=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
 if #old>0 then Duel.SendtoGrave(old,REASON_RULE) end
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<3 then return end
 local active=RESET_EVENT|(RESETS_STANDARD&~RESET_TOFIELD)
 local linked=active&~RESET_TOGRAVE&~RESET_LEAVE
 local relation=FLAG_MAXIMUM_SIDE_RELATION+c:GetCardID()
 c:RegisterFlagEffect(FLAG_MAXIMUM_CENTER,active,0,1)
 for _,side in ipairs({l,r}) do
  side:RegisterFlagEffect(FLAG_MAXIMUM_SIDE,active,0,1)
  side:RegisterFlagEffect(relation,linked,0,1)
 end
 -- The zone selector asks for the current side name before leaving the GY.
 -- Expose the printed script briefly when a GY name effect hides it.
 local restore={}
 for _,side in ipairs({l,r}) do
  if not side:IsCode(side:GetOriginalCode()) then
   local name=Effect.CreateEffect(e:GetHandler())
   name:SetType(EFFECT_TYPE_SINGLE)
   name:SetCode(EFFECT_CHANGE_CODE)
   name:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
   name:SetRange(LOCATION_GRAVE)
   name:SetValue(side:GetOriginalCode())
   name:SetReset(RESET_EVENT|RESETS_STANDARD)
   side:RegisterEffect(name)
   table.insert(restore,name)
  end
 end
 local trio=Group.FromCards(c,l,r)
 if Duel.SpecialSummon(trio,SUMMON_TYPE_MAXIMUM,tp,tp,false,false,POS_FACEUP_ATTACK)~=3 then
  for _,ef in ipairs(restore) do ef:Reset() end
  c:ResetFlagEffect(FLAG_MAXIMUM_CENTER)
  for _,side in ipairs({l,r}) do
   side:ResetFlagEffect(FLAG_MAXIMUM_SIDE)
   side:ResetFlagEffect(relation)
  end
  return
 end
 local history=RESET_EVENT|(RESETS_STANDARD&~RESET_TOGRAVE&~RESET_LEAVE)
 c:RegisterFlagEffect(FLAG_MAXIMUM_CENTER_PREONFIELD,history,0,1)
 for _,side in ipairs({l,r}) do side:RegisterFlagEffect(FLAG_MAXIMUM_SIDE_PREONFIELD,history,0,1) end
end
