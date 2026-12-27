local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.codes(c)
 local out,seen={},{}
 local m=c.material or (_G["c"..c:GetOriginalCode()] or {}).material
 if type(m)=="table" then
  for k,v in pairs(m) do
   local code=type(v)=="number" and v or (v==true and k or nil)
   if type(code)=="number" and code>1000 and not seen[code] then
    out[#out+1]=code seen[code]=true
   end
  end
 end
 table.sort(out)
 return out
end
function s.named(c) return c:IsType(TYPE_FUSION) and #s.codes(c)>0 end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,e:GetHandler()) and Duel.IsExistingMatchingCard(s.named,tp,LOCATION_EXTRA,0,1,nil) end
 local g=Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,2,e:GetHandler())
 e:SetLabel(Duel.SendtoGrave(g,REASON_COST))
end
-- Use only the controller's hand and Monster Zones, including set monsters.
-- The revealed Fusion still validates the complete combination.
function s.material_candidate(tc,e,fc)
 return tc:IsMonster() and tc:IsAbleToGrave() and not tc:IsImmuneToEffect(e)
  and tc:IsCanBeFusionMaterial(fc,SUMMON_TYPE_FUSION)
end
function s.op(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 local g=Duel.SelectMatchingCard(tp,s.named,tp,LOCATION_EXTRA,0,1,1,nil)
 local fc=g:GetFirst()
 if not fc then return end
 Duel.ConfirmCards(1-tp,g)
 local codes=s.codes(fc)
 if #codes==0 then return end
 local code=codes[1]
 if #codes>1 then
  local options={}
  for i,v in ipairs(codes) do
   options[i]=v<<20
  end
  code=codes[Duel.SelectOption(tp,table.unpack(options))+1]
 end
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_CHANGE_CODE) a:SetValue(code)
 a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(a)
 if e:GetLabel()~=2 then return end
 Duel.BreakEffect()
 local mg=Duel.GetMatchingGroup(s.material_candidate,tp,LOCATION_HAND|LOCATION_MZONE,0,nil,e,fc)
 if not fc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false,POS_FACEUP) or not fc:CheckFusionMaterial(mg,nil,tp) then return end
 if not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 local sg=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp)
 if not sg or #sg==0 then return end
 fc:SetMaterial(sg)
 if Duel.SendtoGrave(sg,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)~=#sg then return end
 if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then
  fc:CompleteProcedure()
  local b=Effect.CreateEffect(c)
  b:SetType(EFFECT_TYPE_FIELD) b:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
  b:SetProperty(EFFECT_FLAG_PLAYER_TARGET) b:SetTargetRange(1,0)
  b:SetReset(RESET_PHASE|PHASE_END) Duel.RegisterEffect(b,tp)
 end
end
