local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_IMMUNE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019719,slot))
 return e
end
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.lf(c,e,tp,mc)
 return c:IsSetCard(0x135) and c:IsLinkMonster() and c:GetLink()>mc:GetLink() and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0 and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_LINK,tp,true,false)
end
function s.tf(c,e,tp)
 return c:IsFaceup() and c:IsRace(RACE_CYBERSE) and c:IsLinkMonster() and c:IsAbleToGrave() and Duel.IsExistingMatchingCard(s.lf,tp,LOCATION_EXTRA,0,1,nil,e,tp,c)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.tf(chkc,e,tp) end
 if chk==0 then return Duel.IsExistingTarget(s.tf,tp,LOCATION_MZONE,0,1,nil,e,tp) end
 Duel.SelectTarget(tp,s.tf,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
end
function s.sp(c,e,tp) return c:IsSetCard(0x135) and c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.lock(e,c) return not c:IsCode(11738489,190019718) end
function s.immune(e,re) return e:GetHandlerPlayer()~=re:GetOwnerPlayer() end
function s.op(e,tp)
 local mc=Duel.GetFirstTarget() if not mc:IsRelateToEffect(e) or not mc:IsFaceup() then return end
 local g=Duel.SelectMatchingCard(tp,s.lf,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,mc) local c=g:GetFirst() if not c then return end
 c:SetMaterial(Group.FromCards(mc))
 if Duel.SendtoGrave(mc,REASON_MATERIAL+REASON_LINK)==0 then return end
 if Duel.SpecialSummon(c,SUMMON_TYPE_LINK,tp,tp,true,false,POS_FACEUP)==0 then return end
 c:CompleteProcedure()
 local available={1,2,3,4}
 local n=c:IsCode(190019718) and 4 or 2
 for i=1,n do
  local opts={} for j,v in ipairs(available) do opts[j]=aux.Stringid(id,v-1) end
  local k=n==4 and 1 or Duel.SelectOption(tp,table.unpack(opts))+1
  local v=table.remove(available,k)
  if v==1 then local x=Effect.CreateEffect(c) x:SetType(EFFECT_TYPE_SINGLE) x:SetCode(EFFECT_UPDATE_ATTACK) x:SetValue(3000) x:SetReset(RESET_EVENT+RESETS_STANDARD_DISABLE) c:RegisterEffect(x)
  elseif v==2 then local x=Effect.CreateEffect(c) x:SetType(EFFECT_TYPE_SINGLE) x:SetCode(EFFECT_IMMUNE_EFFECT) x:SetValue(s.immune) x:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,2) c:RegisterEffect(packProtectionHint(x))
  elseif v==3 then local sg=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,0,2,nil) Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
  else local ct=math.min(2,Duel.GetLocationCount(tp,LOCATION_MZONE)) if ct>0 then local sg=Duel.SelectMatchingCard(tp,s.sp,tp,LOCATION_GRAVE,0,0,ct,nil,e,tp) if #sg>0 then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) end end end
 end
 for _,code in ipairs({EFFECT_CANNOT_SUMMON,EFFECT_CANNOT_SPECIAL_SUMMON}) do local x=Effect.CreateEffect(e:GetHandler()) x:SetType(EFFECT_TYPE_FIELD) x:SetCode(code) x:SetProperty(EFFECT_FLAG_PLAYER_TARGET) x:SetTargetRange(1,0) x:SetTarget(s.lock) x:SetReset(RESET_PHASE+PHASE_END) Duel.RegisterEffect(packProtectionHint(x),tp) end
 local x=Effect.CreateEffect(e:GetHandler()) x:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS) x:SetCode(EVENT_PHASE+PHASE_END) x:SetCountLimit(1) x:SetOperation(function() Duel.Damage(tp,3000,REASON_EFFECT) end) x:SetReset(RESET_PHASE+PHASE_END) Duel.RegisterEffect(x,tp)
end
