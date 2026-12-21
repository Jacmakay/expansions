local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_ACTIVATE) e:SetCode(EVENT_FREE_CHAIN) e:SetTarget(s.tg) e:SetOperation(s.op)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetProperty(EFFECT_FLAG_SINGLE_RANGE) a:SetRange(LOCATION_HAND|LOCATION_GRAVE) a:SetCode(EFFECT_CHANGE_CODE) a:SetValue(190019669) c:RegisterEffect(a)
 c:RegisterEffect(e)
end
function s.mat(c) return c:IsMonster() and c:IsRace(RACE_MACHINE) and c:IsAbleToDeck() end
function s.atk(c) return math.max(0,c:IsFacedown() and c:GetBaseAttack() or c:GetAttack()) end
function s.check(g,tp,rc)
 if #g==0 then return false end
 local need=math.max(0,rc:GetAttack())
 local total=g:GetSum(s.atk)
 if total<need then return false end
 if #g>1 and g:IsExists(function(tc) return total-s.atk(tc)>=need end,1,nil) then
  return false,true
 end
 return Duel.GetMZoneCount(tp,g)>0
end
function s.rf(c,e,tp,mg)
 return c:IsType(TYPE_RITUAL) and c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,false,POS_FACEUP) and aux.SelectUnselectGroup(mg,e,tp,1,#mg,function(g) return s.check(g,tp,c) end,0)
end
function s.pool(tp) return Duel.GetMatchingGroup(s.mat,tp,LOCATION_GRAVE,0,nil) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rf,tp,LOCATION_EXTRA,0,1,nil,e,tp,s.pool(tp)) or s.fc(e,tp) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local mg=s.pool(tp)
 local rg=Duel.GetMatchingGroup(s.rf,tp,LOCATION_EXTRA,0,nil,e,tp,mg)
 local f=s.fc(e,tp)
 if f and (#rg==0 or Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1))==1) then s.fusion(e,tp) return end
 if #rg==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local rc=rg:Select(tp,1,1,nil):GetFirst()
 local g=aux.SelectUnselectGroup(mg,e,tp,1,#mg,function(g) return s.check(g,tp,rc) end,1,tp,HINTMSG_TODECK)
 if #g==0 then return end
 rc:SetMaterial(g)
 if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)~=#g then return end
 if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,false,POS_FACEUP)==0 then return end
 rc:CompleteProcedure()
end

function s.fpool(e,tp)
 local mg=Duel.GetMatchingGroup(function(tc)
  return tc:IsMonster() and tc:IsAbleToDeck() and not tc:IsImmuneToEffect(e)
   and (tc:IsLocation(LOCATION_GRAVE) or (tc:IsFaceup() and tc:IsNotMaximumModeSide()))
 end,tp,LOCATION_GRAVE,0,nil)
 local fg=Duel.GetMatchingGroup(function(fc)
  return fc:IsType(TYPE_FUSION) and fc:IsRace(RACE_GALAXY) and fc:IsAttribute(ATTRIBUTE_DARK)
   and fc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false,POS_FACEUP)
   and fc:CheckFusionMaterial(mg,nil,tp)
 end,tp,LOCATION_EXTRA,0,nil)
 return fg,mg
end
function s.fc(e,tp)
 local fg=s.fpool(e,tp)
 return #fg>0
end
function s.fusion(e,tp)
 local fg,mg=s.fpool(e,tp)
 if #fg==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local fc=fg:Select(tp,1,1,nil):GetFirst()
 local sg=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp)
 if not sg or #sg==0 then return end
 fc:SetMaterial(sg)
 if Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)~=#sg then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then fc:CompleteProcedure() end
end
