--Kruhoax Parasite
local s,id=GetID()
function s.initial_effect(c)
 local sp=Effect.CreateEffect(c)
 sp:SetType(EFFECT_TYPE_FIELD)
 sp:SetCode(EFFECT_SPSUMMON_PROC)
 sp:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 sp:SetRange(LOCATION_HAND)
 sp:SetCondition(s.spcon)
 c:RegisterEffect(sp)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_DRAW)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.dark(c)
 return c:IsMonster() and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_SPELLCASTER)
end
function s.costfilter(c)
 return s.dark(c) and c:IsAbleToDeckAsCost()
end
function s.handfilter(c)
 return s.dark(c) and c:IsAbleToGraveAsCost()
end
function s.anyhand(c)
 return c:IsAbleToGraveAsCost()
end
function s.monhand(c)
 return c:IsMonster() and c:IsAbleToGraveAsCost()
end
function s.anydeck(c)
 return c:IsMonster() and c:IsAbleToDeckAsCost()
end
function s.recoverfilter(c)
 return c:IsCode(190019805,190019806) and c:IsAbleToHand()
end
function s.recover(e,tp)
 if Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.recoverfilter),tp,LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.recoverfilter),tp,LOCATION_GRAVE,0,1,1,nil)
  if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
 end
end
function s.matfilter(c,recycle)
 if not c:IsMonster() then return false end
 if c:IsLocation(LOCATION_MZONE) and not c:IsFaceup() then return false end
 if recycle then return c:IsAbleToDeck() end
 return c:IsAbleToGrave()
end
function s.groupcheck(tp,sg,fc)
 return sg:IsExists(s.dark,1,nil)
end
function s.fusfilter(c,e,tp,mg,ignore_dark)
 if not c:IsType(TYPE_FUSION) or not c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) then return false end
 local prev=Fusion.CheckAdditional
 if not ignore_dark then Fusion.CheckAdditional=s.groupcheck end
 local ok=c:CheckFusionMaterial(mg,nil,tp)
 Fusion.CheckAdditional=prev
 return ok
end
function s.pool(tp,recycle)
 local g
 if recycle then g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.matfilter),tp,LOCATION_MZONE|LOCATION_GRAVE,0,nil,true)
 else g=Duel.GetFusionMaterial(tp):Filter(function(c)
  return c:IsControler(tp) and c:IsLocation(LOCATION_HAND|LOCATION_MZONE) and s.matfilter(c,false)
 end,nil) end
 return g
end
function s.can_fuse(e,tp,recycle,ignore_dark)
 local mg=s.pool(tp,recycle)
 return Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,ignore_dark)
end
function s.fuse(e,tp,recycle,ignore_dark)
 local mg=s.pool(tp,recycle)
 local fg=Duel.GetMatchingGroup(s.fusfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg,ignore_dark)
 if #fg==0 then return nil end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local fc=fg:Select(tp,1,1,nil):GetFirst()
 local prev=Fusion.CheckAdditional
 if not ignore_dark then Fusion.CheckAdditional=s.groupcheck end
 local mat=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp)
 Fusion.CheckAdditional=prev
 if not mat or #mat==0 then return nil end
 local used=mat:IsContains(e:GetHandler())
 fc:SetMaterial(mat)
 local moved
 if recycle then moved=Duel.SendtoDeck(mat,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
 else moved=Duel.SendtoGrave(mat,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION) end
 if moved~=#mat then return nil end
 Duel.BreakEffect()
 if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then
  fc:CompleteProcedure()
  return fc,used
 end
 return nil
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.anyhand,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.anyhand,tp,LOCATION_HAND,0,1,1,nil)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.spcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  if s.can_fuse(e,tp,false,true) then return true end
  -- A changed attribute may enable a Fusion not currently available.
  return e:GetHandler():IsFaceup() and #s.pool(tp,false)>=2 and Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_EXTRA,0,1,nil,TYPE_FUSION)
 end
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if c:IsFaceup() and c:IsRelateToEffect(e) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  local a=Duel.AnnounceAttribute(tp,1,ATTRIBUTE_ALL)
  local p=Effect.CreateEffect(c)
  p:SetType(EFFECT_TYPE_SINGLE)
  p:SetCode(EFFECT_CHANGE_ATTRIBUTE)
  p:SetValue(a)
  p:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
  c:RegisterEffect(p)
 end
 local fc,used=s.fuse(e,tp,false,true)
 if fc and used and Duel.IsPlayerCanDraw(tp,1) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then Duel.Draw(tp,1,REASON_EFFECT) end
end
