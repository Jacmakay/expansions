-- Resurreccion: Segunda Etapa
local s,id=GetID()
local function ownmaterial(c,e,tp)
 return c:IsControler(tp) and (c:IsLocation(LOCATION_HAND) or c:IsLocation(LOCATION_MZONE))
end
function s.initial_effect(c)
 local e=Ritual.CreateProc({handler=c,lvtype=RITPROC_GREATER,filter=s.ritfilter,location=LOCATION_EXTRA,
  matfilter=s.matfilter,extrafil=s.extrafil,forcedselection=s.checkgrave,requirementfunc=s.level,customoperation=s.ritop})
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_ATKCHANGE)
 c:RegisterEffect(e)
end
function s.ritfilter(c) return c:IsCode(190019833) end
function s.gravefilter(c) return c:IsCode(190019832) and c:IsAbleToExtra() end
function s.extrafil(e,tp)
 return Duel.GetMatchingGroup(aux.NecroValleyFilter(s.gravefilter),tp,LOCATION_GRAVE,0,nil)
end
function s.matfilter(c,e,tp)
 return ownmaterial(c,e,tp) or (c:IsControler(tp) and c:IsLocation(LOCATION_GRAVE) and s.gravefilter(c))
end
function s.level(c,rc)
 if c:IsLocation(LOCATION_GRAVE) and c:IsCode(190019832) then return 8 end
 return c:GetLevel()
end
function s.checkgrave(e,tp,g,rc)
 local n=g:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)
 return n<=1,n>1
end
function s.ritop(mat,e,tp,eg,ep,ev,re,r,rp,tc)
 local first=mat:IsExists(Card.IsCode,1,nil,190019832)
 local gy=mat:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
 local hf=mat-gy
 tc:SetMaterial(mat)
 if #gy>0 then
  Duel.SendtoDeck(gy,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)
  if gy:FilterCount(Card.IsLocation,nil,LOCATION_EXTRA)~=#gy then return end
 end
 if #hf>0 then Duel.ReleaseRitualMaterial(hf) end
 Duel.BreakEffect()
 if Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then
  tc:CompleteProcedure()
  if first then
   local e1=Effect.CreateEffect(e:GetHandler())
   e1:SetType(EFFECT_TYPE_SINGLE)
   e1:SetCode(EFFECT_UPDATE_ATTACK)
   e1:SetValue(1000)
   e1:SetReset(RESET_EVENT|RESETS_STANDARD)
   tc:RegisterEffect(e1)
  end
 end
end
s.listed_names={190019832,190019833}
