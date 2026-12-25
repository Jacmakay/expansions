--Perfect Dragonic Requiem Technique: Final Red Flare
local s,id=GetID()
function s.initial_effect(c)
 local e=Fusion.CreateSummonEff({handler=c,fusfilter=s.fusfilter,extrafil=s.extrafil,extraop=s.extraop,stage2=s.stage2})
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 c:RegisterEffect(e)
end
function s.fusfilter(c)
 return c:IsCode(190019531)
end
function s.gyfilter(c)
 return c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_DRAGON) and c:IsAbleToDeck()
end
function s.extrafil(e,tp,mg)
 return Duel.GetMatchingGroup(s.gyfilter,tp,LOCATION_GRAVE,0,nil),nil
end
function s.extraop(e,tc,tp,sg)
 local g=sg:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
 if #g>0 then
  Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
  sg:Sub(g)
 end
 return true
end
function s.stage2(e,tc,tp,sg,chk)
 if chk~=1 then return end
 local a=Effect.CreateEffect(e:GetHandler())
 a:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 a:SetCode(EVENT_PHASE|PHASE_END)
 a:SetCountLimit(1)
 a:SetCondition(function() return Duel.GetTurnPlayer()==tp end)
 a:SetOperation(function() Duel.Damage(tp,2400,REASON_EFFECT) end)
 Duel.RegisterEffect(a,tp)
end
