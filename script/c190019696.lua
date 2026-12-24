-- Niva The Greater Titan of Arcane Earth | Rush Duel
local s,id=GetID()
function s.initial_effect(c)

 c:RegisterEffect(aux.summonproc(c,true,true,1,1,SUMMON_TYPE_TRIBUTE+1,aux.Stringid(id,0),s.tribute))
 local mat=Effect.CreateEffect(c)
 mat:SetType(EFFECT_TYPE_SINGLE)
 mat:SetCode(EFFECT_ADD_RACE)
 mat:SetOperation(s.fusiononly)
 mat:SetValue(RACE_ROCK|RACE_GALAXY)
 c:RegisterEffect(mat)
 local dark=mat:Clone()
 dark:SetCode(EFFECT_ADD_ATTRIBUTE)
 dark:SetValue(ATTRIBUTE_DARK)
 c:RegisterEffect(dark)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.tribute(tc) return tc:IsAttribute(ATTRIBUTE_DARK|ATTRIBUTE_LIGHT|ATTRIBUTE_EARTH) end
function s.fusiononly(fc,st,tp) return (st&MATERIAL_FUSION)~=0 or (st&SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end

function s.addable(tc)
 return (tc:IsRace(RACE_ROCK) or (tc:IsRace(RACE_GALAXY) and tc:IsAttribute(ATTRIBUTE_DARK) and tc:IsDefense(1300))) and tc:IsAbleToHand()
end
function s.take(tp)
 if not Duel.IsExistingMatchingCard(s.addable,tp,LOCATION_GRAVE,0,1,nil) then return false end
 
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local tc=Duel.SelectMatchingCard(tp,s.addable,tp,LOCATION_GRAVE,0,1,1,nil):GetFirst()
 if not tc or Duel.SendtoHand(tc,nil,REASON_EFFECT)==0 or not tc:IsLocation(LOCATION_HAND) then return false end
 Duel.ConfirmCards(1-tp,tc)
 return true
end

function s.mat(tc,e)
 return tc:IsMonster() and tc:IsAbleToGrave() and not tc:IsImmuneToEffect(e)
end
function s.fc(tc,e,tp,mg)
 return tc:IsType(TYPE_FUSION) 
  and tc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
  and tc:CheckFusionMaterial(mg,nil,tp)
end
function s.pool(e,tp)
 local mg=Duel.GetMatchingGroup(s.mat,tp,LOCATION_MZONE,0,nil,e)
 return Duel.GetMatchingGroup(s.fc,tp,LOCATION_EXTRA,0,nil,e,tp,mg),mg
end
function s.fuse(e,tp)
 local fg,mg=s.pool(e,tp)
 if #fg==0 or not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local fc=fg:Select(tp,1,1,nil):GetFirst()
 local g=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp)
 if not g or #g==0 then return end
 fc:SetMaterial(g)
 if Duel.SendtoGrave(g,REASON_EFFECT|REASON_FUSION|REASON_MATERIAL)~=#g then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then fc:CompleteProcedure() end
end

function s.operation(e,tp)
 local c=e:GetHandler()
 if s.take(tp) then s.fuse(e,tp) end
end
