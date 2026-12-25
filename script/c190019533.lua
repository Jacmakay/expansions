local s,id=GetID()
function s.ign(c,cost,hard)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE)
 if hard then e:SetCountLimit(1,id) else e:SetCountLimit(1) end
 e:SetCost(cost) e:SetOperation(s.op) c:RegisterEffect(e) return e
end
function s.mill(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end Duel.DiscardDeck(tp,2,REASON_COST)
end
function s.earth(c) return c:IsAttribute(ATTRIBUTE_EARTH) and c:IsRace(RACE_MACHINE) end
function s.equal(c) return c:GetBaseAttack()==c:GetBaseDefense() end
function s.rec(c) return s.earth(c) and c:IsAbleToDeckAsCost() end
function s.recycle(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rec,tp,LOCATION_GRAVE,0,2,nil) end
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.rec,tp,LOCATION_GRAVE,0,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.pay(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,e:GetHandler()) end
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,1,e:GetHandler()),REASON_COST)
end
function s.boost(c,n)
 for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE}) do local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(code) e:SetValue(n) e:SetReset(RESET_EVENT|RESETS_STANDARD) c:RegisterEffect(e) end
end
function s.add(tp,f,optional)
 if not Duel.IsExistingMatchingCard(f,tp,LOCATION_GRAVE,0,1,nil) then return end
 if optional and not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil) if Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.initial_effect(c) s.ign(c,s.cost,false) end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,e:GetHandler()) end
 local g=Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,2,e:GetHandler()) e:SetLabel(Duel.SendtoGrave(g,REASON_COST))
end
function s.named(c) local f=_G["c"..c:GetOriginalCode()] return c:IsType(TYPE_FUSION) and f and type(f.material)=="table" and #f.material>0 end
function s.op(e,tp)
 local c=e:GetHandler() if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 local g=Duel.SelectMatchingCard(tp,s.named,tp,LOCATION_EXTRA,0,1,1,nil) local fc=g:GetFirst() if not fc then return end Duel.ConfirmCards(1-tp,g)
 local codes=_G["c"..fc:GetOriginalCode()].material local code=Duel.AnnounceCard(tp,table.unpack(codes))
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_CHANGE_CODE) a:SetValue(code) a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(a)
 if e:GetLabel()==2 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
 local mg=Duel.GetFusionMaterial(tp) if fc:CheckFusionMaterial(mg,nil,tp) and fc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) then
 local sg=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp) if #sg>0 then fc:SetMaterial(sg) Duel.SendtoGrave(sg,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION) if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then fc:CompleteProcedure() local b=Effect.CreateEffect(c) b:SetType(EFFECT_TYPE_FIELD) b:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON) b:SetProperty(EFFECT_FLAG_PLAYER_TARGET) b:SetTargetRange(1,0) b:SetReset(RESET_PHASE|PHASE_END) Duel.RegisterEffect(b,tp) end end end end
end
