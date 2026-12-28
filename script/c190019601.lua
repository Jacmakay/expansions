-- Ori The Strongest Sage (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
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

function s.temp(c,source,code,value,turns)
 local ef=Effect.CreateEffect(source)
 ef:SetType(EFFECT_TYPE_SINGLE)
 ef:SetCode(code)
 ef:SetValue(value)
 ef:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,turns)
 c:RegisterEffect(ef)
end

function s.spell(c)
 return c:IsType(TYPE_SPELL) and c:IsAbleToGraveAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.spell,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.spell,tp,LOCATION_HAND,0,1,1,nil)
 Duel.SendtoGrave(g,REASON_COST)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsLevelAbove(1) end
end

function s.operation(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 local lv=c:GetLevel()
 s.temp(c,c,EFFECT_UPDATE_LEVEL,4,1)
 if c:GetLevel()<=lv then return end
 Duel.BreakEffect()
 s.fuse(e,tp)
end
