local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019669,slot))
 return e
end
function s.initial_effect(c)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_ACTIVATE) e:SetCode(EVENT_FREE_CHAIN) e:SetTarget(s.tg) e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.mat(c) return c:IsMonster() and c:IsRace(RACE_MACHINE) and (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and c:IsAbleToGrave() end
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
function s.pool(tp) return Duel.GetMatchingGroup(s.mat,tp,LOCATION_HAND|LOCATION_MZONE,0,nil) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rf,tp,LOCATION_EXTRA,0,1,nil,e,tp,s.pool(tp)) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local mg=s.pool(tp)
 local rg=Duel.GetMatchingGroup(s.rf,tp,LOCATION_EXTRA,0,nil,e,tp,mg)
 if #rg==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local rc=rg:Select(tp,1,1,nil):GetFirst()
 local g=aux.SelectUnselectGroup(mg,e,tp,1,#mg,function(g) return s.check(g,tp,rc) end,1,tp,HINTMSG_TOGRAVE)
 if #g==0 then return end
 rc:SetMaterial(g)
 if Duel.SendtoGrave(g,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)~=#g then return end
 if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,false,POS_FACEUP)==0 then return end
 rc:CompleteProcedure()
 local a=Effect.CreateEffect(e:GetHandler()) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_UPDATE_ATTACK) a:SetValue(1000) a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_OPPO_TURN,1) rc:RegisterEffect(a)
 local b=a:Clone() b:SetCode(EFFECT_INDESTRUCTABLE_EFFECT) b:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end) rc:RegisterEffect(packProtectionHint(b))
 if #g>=3 and Duel.IsExistingMatchingCard(Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then Duel.Destroy(Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,2,nil),REASON_EFFECT) end
end
