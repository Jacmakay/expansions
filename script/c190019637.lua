-- Quandrafinales — Seraphim of Absolute Darkness (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 local boost=Effect.CreateEffect(c)
 boost:SetType(EFFECT_TYPE_SINGLE)
 boost:SetCode(EFFECT_UPDATE_ATTACK)
 boost:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 boost:SetRange(LOCATION_MZONE)
 boost:SetValue(s.gain)
 c:RegisterEffect(boost)
 local sub=Effect.CreateEffect(c)
 sub:SetType(EFFECT_TYPE_FIELD)
 sub:SetCode(EFFECT_FUSION_SUBSTITUTE)
 sub:SetRange(LOCATION_MZONE)
 sub:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
 sub:SetTargetRange(LOCATION_MZONE|LOCATION_GRAVE|LOCATION_HAND,LOCATION_MZONE|LOCATION_GRAVE)
 sub:SetValue(s.sub)
 c:RegisterEffect(sub)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return #s.pool(e,tp)>0 end
end

function s.dark(c)
 return c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_FIEND|RACE_WARRIOR)
end

function s.pay(c)
 return c:IsAbleToGraveAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.pay,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.pay,tp,LOCATION_HAND,0,1,1,nil)
 Duel.SendtoGrave(g,REASON_COST)
end

s.listed_names={94820406}
function s.ally(c)
 return c:IsFaceup() and c:IsNotMaximumModeSide() and s.dark(c)
end
function s.gain(e,c)
 return Duel.GetMatchingGroupCount(s.ally,c:GetControler(),LOCATION_MZONE,0,c)*1000
end
-- Only the selected Fiend Fusions that mention Dark Fusion qualify.
-- The engine's named-material matching consumes the substitute once.
function s.sub(e,fc)
 return s.active==e:GetHandler() and fc and fc:IsRace(RACE_FIEND) and fc:ListsCode(94820406,160461026)
end
function s.mat(c,e)
 return c:IsMonster() and c:IsNotMaximumModeSide() and c:IsAbleToDeck() and not c:IsImmuneToEffect(e)
end

function s.fc(c,e,tp,g)
 return c:IsType(TYPE_FUSION) and c:IsRace(RACE_FIEND) and c:ListsCode(94820406,160461026)
  and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,true,false,POS_FACEUP_ATTACK)
  and c:CheckFusionMaterial(g,nil,tp)
end
function s.pool(e,tp)
 local mg=Duel.GetMatchingGroup(s.mat,tp,LOCATION_MZONE|LOCATION_GRAVE|LOCATION_HAND,LOCATION_MZONE|LOCATION_GRAVE,nil,e)
 s.active=e:GetHandler()
 local fg=Duel.GetMatchingGroup(s.fc,tp,LOCATION_EXTRA,0,nil,e,tp,mg)
 s.active=nil
 return fg,mg
end
function s.fuse(e,tp)
 local fg,mg=s.pool(e,tp)
 if #fg==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local fc=fg:Select(tp,1,1,nil):GetFirst()
 s.active=e:GetHandler()
 local sg=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp)
 s.active=nil
 if not sg or #sg==0 then return end
 local hand=sg:Filter(Card.IsLocation,nil,LOCATION_HAND)
 if #hand>0 then Duel.ConfirmCards(1-tp,hand) end
 fc:SetMaterial(sg)
 local all=sg:AddMaximumCheck()
 if Duel.SendtoDeck(all,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)~=#all then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,true,false,POS_FACEUP_ATTACK)>0 then fc:CompleteProcedure() end
end

function s.operation(e,tp)
 s.fuse(e,tp)
end
