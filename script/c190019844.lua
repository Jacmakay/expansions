-- Sacred Gauntlet of Yggdrasil
local s,id=GetID()
local function recycle(c)
 if c:IsMonster() and c:IsType(TYPE_FUSION|TYPE_RITUAL) then return c:IsAbleToExtraAsCost() end
 return c:IsAbleToDeckOrExtraAsCost()
end
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.spfilter(c,e,tp)
 return c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.pool(e,tp)
 return Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,LOCATION_GRAVE,nil,e,tp)
end
-- Ensure at least one revivable monster remains after the three-card cost.
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(recycle,tp,LOCATION_GRAVE,0,nil)
 local sp=s.pool(e,tp)
 local function ok(sg) return #(sp-sg)>0 end
 if chk==0 then return #g>=3 and aux.SelectUnselectGroup(g,e,tp,3,3,ok,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,3,3,ok,1,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and #s.pool(e,tp)>0 end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,PLAYER_ALL,LOCATION_GRAVE)
end
function s.operation(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 local g=s.pool(e,tp)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=g:Select(tp,1,1,nil):GetFirst()
 if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
 local x=Effect.CreateEffect(e:GetHandler())
 x:SetType(EFFECT_TYPE_FIELD)
 x:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
 x:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
 x:SetTargetRange(LOCATION_MZONE,0)
 x:SetLabel(tc:GetFieldID())
 x:SetTarget(function(e,c) return c:GetFieldID()~=e:GetLabel() end)
 x:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(x,tp)
end
