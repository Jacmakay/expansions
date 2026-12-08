-- Arcane Zero Ritual Summon
local s,id=GetID()
-- FIX: explicit Graveyard materials must not pass the core ordinary
-- Ritual Material check, which requires EFFECT_EXTRA_RITUAL_MATERIAL in GY.
-- The spell itself supplies that permission, as with Ritual.CreateProc extrafil.
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TODECK)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.galaxy(c)
 return c:IsMonster() and c:IsRace(RACE_GALAXY) and not c:IsType(TYPE_XYZ|TYPE_LINK)
end
function s.matfilter(c,e)
 return s.galaxy(c) and (c:IsAbleToDeck() or c:IsAbleToExtra())
  and (not c:IsLocation(LOCATION_MZONE) or not c:IsImmuneToEffect(e))
end
function s.pool(e,tp)
 return Duel.GetMatchingGroup(aux.NecroValleyFilter(s.matfilter),tp,LOCATION_MZONE|LOCATION_GRAVE,0,nil,e)
end
function s.level(c)
 -- Transam Dragon of Zero changes to Level 0 after reaching the GY.
 if c:IsLocation(LOCATION_HAND) and c:IsOriginalCode(190019827) then return 6 end
 local lv=c:GetLevel()
 return lv==0 and 6 or lv
end
function s.forritual(c,rc,tp)
 if c==rc then return false end
 -- The spell explicitly permits GY materials. The core's ordinary check
 -- rejects GY monsters without their own extra-ritual-material permission.
 -- The GY pool has already checked race, recycling, and Necrovalley.
 if not c:IsLocation(LOCATION_GRAVE) and not c:IsCanBeRitualMaterial(rc,tp) then return false end
 if rc.mat_filter and not rc.mat_filter(c,tp) then return false end
 return true
end
function s.check(rc,tp)
 local need=math.max(1,rc:GetLevel())
 return function(g)
  local total=g:GetSum(s.level)
  if total<need then return false end
  -- Do not use more monsters than are needed for this Ritual Summon.
  for tc in g:Iter() do if total-s.level(tc)>=need then return false,true end end
  return Duel.GetLocationCountFromEx(tp,tp,g,rc)>0
 end
end
function s.ritfilter(rc,e,tp,mg)
 if not (rc:IsOriginalType(TYPE_RITUAL) and rc:IsMonster() and rc:IsRace(RACE_GALAXY)
  and rc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true,POS_FACEUP)) then return false end
 local g=mg:Filter(s.forritual,nil,rc,tp)
 return aux.SelectUnselectGroup(g,e,tp,1,math.max(1,rc:GetLevel()),s.check(rc,tp),0)
end
function s.canrit(e,tp,mg)
 return Duel.IsExistingMatchingCard(s.ritfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg)
end
function s.discardfilter(c,e,tp,mg,ready)
 if not c:IsAbleToGraveAsCost() then return false end
 if ready then return true end
 if not s.matfilter(c,e) then return false end
 -- A card sent as the cost may itself become a GY Ritual Material.
 local g=mg:Clone()
 g:AddCard(c)
 return s.canrit(e,tp,g)
end
function s.discards(e,tp)
 local mg=s.pool(e,tp)
 local ready=s.canrit(e,tp,mg)
 return Duel.GetMatchingGroup(s.discardfilter,tp,LOCATION_HAND,0,nil,e,tp,mg,ready)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local dg=s.discards(e,tp)
 if chk==0 then return #dg>0 end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(dg:Select(tp,1,1,nil),REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.canrit(e,tp,s.pool(e,tp)) or #s.discards(e,tp)>0 end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.operation(e,tp)
 local mg=s.pool(e,tp)
 local rg=Duel.GetMatchingGroup(s.ritfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg)
 if #rg==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local rc=rg:Select(tp,1,1,nil):GetFirst()
 local g=mg:Filter(s.forritual,nil,rc,tp)
 local mat=aux.SelectUnselectGroup(g,e,tp,1,math.max(1,rc:GetLevel()),s.check(rc,tp),1,tp,HINTMSG_TODECK)
 if not mat or #mat==0 or not s.check(rc,tp)(mat) then return end
 rc:SetMaterial(mat)
 Duel.SendtoDeck(mat,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)
 if mat:FilterCount(Card.IsLocation,nil,LOCATION_DECK|LOCATION_EXTRA)~=#mat then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then rc:CompleteProcedure() end
end
