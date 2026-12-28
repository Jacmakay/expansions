-- Dark Dragias — Shadow Awakening | Rush Duel
local s,id=GetID()
function s.initial_effect(c)

 local n=Effect.CreateEffect(c)
 n:SetType(EFFECT_TYPE_SINGLE)
 n:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 n:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
 n:SetCode(EFFECT_CHANGE_CODE)
 n:SetValue(160003025)
 c:RegisterEffect(n)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.mat(tc,e)
 return tc:IsMonster() and (tc:IsAbleToDeck() or tc:IsAbleToExtra()) and not tc:IsImmuneToEffect(e)
end
function s.fc(tc,e,tp,mg)
 return tc:IsType(TYPE_FUSION) and tc:IsAttribute(ATTRIBUTE_DARK) and tc:IsRace(RACE_DRAGON|RACE_HIGHDRAGON)
  and tc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
  and tc:CheckFusionMaterial(mg,nil,tp)
end
function s.pool(e,tp)
 local mg=Duel.GetMatchingGroup(s.mat,tp,LOCATION_MZONE|LOCATION_GRAVE,0,nil,e)
 return Duel.GetMatchingGroup(s.fc,tp,LOCATION_EXTRA,0,nil,e,tp,mg),mg
end
function s.fuse(e,tp)
 local fg,mg=s.pool(e,tp)
 if #fg==0  then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local fc=fg:Select(tp,1,1,nil):GetFirst()
 local g=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp)
 if not g or #g==0 then return end
 fc:SetMaterial(g)
 if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_FUSION|REASON_MATERIAL)~=#g then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then fc:CompleteProcedure() end
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) and Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,nil),REASON_COST)
 Duel.DiscardDeck(tp,3,REASON_COST)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return #s.pool(e,tp)>0 end
end

function s.operation(e,tp)
 local c=e:GetHandler()
 s.fuse(e,tp)
end
