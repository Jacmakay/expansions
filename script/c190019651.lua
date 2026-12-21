local s,id=GetID()
function s.initial_effect(c)
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_FIELD) a:SetCode(EFFECT_CANNOT_LOSE_LP) a:SetProperty(EFFECT_FLAG_PLAYER_TARGET) a:SetRange(LOCATION_DECK|LOCATION_HAND|LOCATION_GRAVE|LOCATION_REMOVED|LOCATION_SZONE) a:SetTargetRange(1,0) a:SetCondition(function(e) return Duel.GetFlagEffect(e:GetHandlerPlayer(),id)==0 end) c:RegisterEffect(a)
 local b=Effect.CreateEffect(c) b:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) b:SetCode(EVENT_ADJUST) b:SetRange(LOCATION_DECK|LOCATION_HAND|LOCATION_GRAVE|LOCATION_REMOVED|LOCATION_SZONE) b:SetOperation(s.op) c:RegisterEffect(b)
end
function s.op(e,tp)
 if Duel.GetLP(tp)>0 or Duel.GetFlagEffect(tp,id)>0 then return end
 Duel.RegisterFlagEffect(tp,id,0,0,1) Duel.SetLP(tp,4000)
 if Duel.IsBattlePhase() and Duel.SkipPhase then Duel.SkipPhase(Duel.GetTurnPlayer(),PHASE_BATTLE,RESET_PHASE|PHASE_BATTLE,1) end
end
