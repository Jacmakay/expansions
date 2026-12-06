-- Resh Shaddoll Incarnation
local s,id=GetID()

local H={}
function H.darkspell(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_SPELLCASTER) end
function H.named(...)
 local codes={...}; return function(c) return c:IsCode(table.unpack(codes)) end
end
function H.exists(tp,f,loc,opp,n) return Duel.IsExistingMatchingCard(f,tp,loc,opp or 0,n or 1,nil) end
function H.select(tp,f,loc,opp,min,max,hint)
 Duel.Hint(HINT_SELECTMSG,tp,hint); return Duel.SelectMatchingCard(tp,f,tp,loc,opp,min,max,nil)
end
function H.handfilter(f) return function(c) return f(c) and c:IsAbleToHand() end end
function H.add(tp,f,opt)
 f=aux.NecroValleyFilter(H.handfilter(f)); if not H.exists(tp,f,LOCATION_GRAVE) then return false end
 if opt and not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return false end
 local g=H.select(tp,f,LOCATION_GRAVE,0,1,1,HINTMSG_ATOHAND)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g); return true end
 return false
end
function H.register(c,typ,code,category,cost,check,op,cond,hard)
 local e=Effect.CreateEffect(c); e:SetType(typ); e:SetCode(code); e:SetCategory(category)
 if typ==EFFECT_TYPE_IGNITION then e:SetRange(LOCATION_MZONE); e:SetCountLimit(1) end
 if hard then e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH) end
 if cond then e:SetCondition(cond) end
 if cost then e:SetCost(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return cost(e,tp,0) end; cost(e,tp,1) end) end
 e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return not check or check(e,tp) end end)
 e:SetOperation(op); c:RegisterEffect(e); return e
end
function H.act(c,cat,cost,check,op,hard,cond,code) return H.register(c,EFFECT_TYPE_ACTIVATE,code or EVENT_FREE_CHAIN,cat,cost,check,op,cond,hard) end
function H.revivefilter(e,tp,f)
 return aux.NecroValleyFilter(function(c) return f(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) end)
end
function H.canrev(e,tp,f) return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and H.exists(tp,H.revivefilter(e,tp,f),LOCATION_GRAVE) end
function H.revive(e,tp,f,opt)
 if not H.canrev(e,tp,f) or (opt and not Duel.SelectYesNo(tp,aux.Stringid(id,0))) then return false end
 local g=H.select(tp,H.revivefilter(e,tp,f),LOCATION_GRAVE,0,1,1,HINTMSG_SPSUMMON)
 return #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0
end

function s.initial_effect(c)
 H.act(c,CATEGORY_SPECIAL_SUMMON|CATEGORY_POSITION|CATEGORY_TOHAND,nil,function(e,tp) return H.canrev(e,tp,H.darkspell) end,function(e,tp)
  if not H.revive(e,tp,H.darkspell,false) then return end
  local f=function(c) return c:IsFaceup() and c:IsCanTurnSet() end
  if H.exists(tp,f,0,LOCATION_MZONE) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then Duel.ChangePosition(H.select(tp,f,0,LOCATION_MZONE,1,1,HINTMSG_POSCHANGE),POS_FACEDOWN_DEFENSE) end
  H.add(tp,H.named(190019805,190019806),true)
 end,false,function(e,tp,eg) return eg:IsExists(function(c) return c:IsMonster() and c:IsPreviousLocation(LOCATION_MZONE) and c:GetPreviousControler()==tp and (c:IsReason(REASON_BATTLE) or (c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp)) end,1,nil) end,EVENT_DESTROYED)
end
