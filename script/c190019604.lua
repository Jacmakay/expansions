-- Ultimate Magic (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_DRAW|CATEGORY_DESTROY|CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON|CATEGORY_ATKCHANGE)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.payment(c)
 return ((c:IsMonster() and c:IsRace(RACE_SPELLCASTER)) or c:IsType(TYPE_SPELL)) and c:IsAbleToDeckOrExtraAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.payment,tp,LOCATION_GRAVE,0,3,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.payment,tp,LOCATION_GRAVE,0,3,3,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.revive(c,e,tp)
 return c:IsRace(RACE_SPELLCASTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.summon(e,tp,limit)
 local n=math.min(limit,Duel.GetLocationCount(tp,LOCATION_MZONE))
 if n<=0 then return end
 if Duel.IsPlayerAffectedByEffect(tp,59822133) then n=1 end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,s.revive,tp,LOCATION_GRAVE,0,1,n,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end

function s.temp(c,source,code,value,turns)
 local ef=Effect.CreateEffect(source)
 ef:SetType(EFFECT_TYPE_SINGLE)
 ef:SetCode(code)
 ef:SetValue(value)
 ef:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,turns)
 c:RegisterEffect(ef)
end

-- Use only the controller's field and Graveyard. The material procedure
-- on the selected Fusion checks its names, races and other restrictions.
function s.mat(c,e)
 return c:IsMonster() and c:IsAbleToDeck() and not c:IsImmuneToEffect(e)
end
function s.fus(c,e,tp,mg)
 return c:IsType(TYPE_FUSION) and c:IsRace(RACE_SPELLCASTER)
  and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
  and c:CheckFusionMaterial(mg,nil,tp)
end
function s.pool(e,tp)
 local mg=Duel.GetMatchingGroup(s.mat,tp,LOCATION_MZONE|LOCATION_GRAVE,0,nil,e)
 return Duel.GetMatchingGroup(s.fus,tp,LOCATION_EXTRA,0,nil,e,tp,mg),mg
end
function s.fuse(e,tp)
 local fg,mg=s.pool(e,tp)
 if #fg==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local fc=fg:Select(tp,1,1,nil):GetFirst()
 local mats=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp)
 if not mats or #mats==0 then return end
 fc:SetMaterial(mats)
 if Duel.SendtoDeck(mats,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)~=#mats then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then fc:CompleteProcedure() end
end

function s.canrevive(e,tp)
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.revive,tp,LOCATION_GRAVE,0,1,nil,e,tp)
end
function s.caster(c)
 return c:IsFaceup() and c:IsRace(RACE_SPELLCASTER)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDraw(tp,2) or Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0 or s.canrevive(e,tp) or #s.pool(e,tp)>0 or Duel.IsExistingMatchingCard(s.caster,tp,LOCATION_MZONE,0,1,nil) end
end

function s.operation(e,tp)
 local a=Duel.IsPlayerCanDraw(tp,2)
 local b=Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0
 local d=s.canrevive(e,tp)
 local f=#s.pool(e,tp)>0
 local g=Duel.GetMatchingGroup(s.caster,tp,LOCATION_MZONE,0,nil)
 if not (a or b or d or f or #g>0) then return end
 local op=Duel.SelectEffect(tp,{a,aux.Stringid(id,0)},{b,aux.Stringid(id,1)},
  {d,aux.Stringid(id,2)},{f,aux.Stringid(id,3)},{#g>0,aux.Stringid(id,4)})
 if op==1 then Duel.Draw(tp,2,REASON_EFFECT)
 elseif op==2 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  Duel.Destroy(Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,2,nil),REASON_EFFECT)
 elseif op==3 then s.summon(e,tp,1)
 elseif op==4 then s.fuse(e,tp)
 elseif op==5 then
  for tc in aux.Next(g) do s.temp(tc,e:GetHandler(),EFFECT_UPDATE_ATTACK,1500,2) end
 end
end
