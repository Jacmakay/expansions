-- Azamina Ceremony of Despair
local s,id=GetID()
local function recycle(c)
 if c:IsMonster() and c:IsType(TYPE_FUSION|TYPE_RITUAL) then return c:IsAbleToExtraAsCost() end
 return c:IsAbleToDeckOrExtraAsCost()
end
local function recost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(recycle,tp,LOCATION_GRAVE,0,3,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,recycle,tp,LOCATION_GRAVE,0,3,3,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.initial_effect(c)
 local e=Ritual.CreateProc({handler=c,lvtype=RITPROC_GREATER,filter=s.ritfilter,location=LOCATION_EXTRA,extrafil=s.extrafil,matfilter=s.ritmat,requirementfunc=s.level,customoperation=s.ritop})
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TODECK)
 e:SetCost(recost)
 c:RegisterEffect(e)
end
function s.level(c,rc) return c:GetLevel() end
function s.gyfilter(c)
 return c:IsMonster() and c:GetLevel()>0 and (c:IsAbleToDeck() or c:IsAbleToExtra())
end
function s.extrafil(e,tp)
 return Duel.GetMatchingGroup(aux.NecroValleyFilter(s.gyfilter),tp,0,LOCATION_GRAVE,nil)
end

function s.ritfilter(c)
 return c:IsRace(RACE_FIEND) and c:IsAttribute(ATTRIBUTE_DARK)
end
function s.ritmat(c,e,tp)
 return c:IsControler(1-tp) and c:IsLocation(LOCATION_GRAVE) and s.gyfilter(c)
end
function s.ritop(mat,e,tp,eg,ep,ev,re,r,rp,rc)
 if #mat==0 then return end
 rc:SetMaterial(mat)
 Duel.SendtoDeck(mat,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)
 if mat:FilterCount(Card.IsLocation,nil,LOCATION_DECK|LOCATION_EXTRA)~=#mat then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then rc:CompleteProcedure() end
end
