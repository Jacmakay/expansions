-- Magiclad Limilth | Creation Pack 01
local s,id=GetID()
function s.initial_effect(c)
    -- Alternate Tribute Summon only. Keep the regular summon and Set rules.
    aux.AddNormalSummonProcedure(c,true,true,1,1,SUMMON_TYPE_TRIBUTE,nil,s.wyrm)

    -- Remember the successful summon only for this Main Phase.
    local a=Effect.CreateEffect(c)
    a:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
    a:SetCode(EVENT_SUMMON_SUCCESS)
    a:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
    a:SetOperation(s.mark)
    c:RegisterEffect(a)
    local b=a:Clone()
    b:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(b)

    local e=Effect.CreateEffect(c)
    e:SetDescription(aux.Stringid(id,0))
    e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON)
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetRange(LOCATION_MZONE)
    e:SetCountLimit(1)
    e:SetCondition(s.ready)
    -- The location of the Fusion Monster defaults to the Extra Deck.
    e:SetTarget(Fusion.SummonEffTG(s.fusion,s.materialfilter))
    e:SetOperation(Fusion.SummonEffOP(s.fusion,s.materialfilter))
    c:RegisterEffect(e)
end
function s.wyrm(c)
    return c:IsRace(RACE_WYRM)
end
function s.mark(e,tp)
    local c=e:GetHandler()
    if Duel.GetTurnPlayer()~=tp or not Duel.IsMainPhase() or not c:IsFaceup() then return end
    c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|Duel.GetCurrentPhase(),0,1)
end
function s.ready(e,tp)
    return Duel.GetTurnPlayer()==tp and Duel.IsMainPhase() and e:GetHandler():GetFlagEffect(id)>0
end
function s.fusion(c)
    return c:IsType(TYPE_FUSION) and c:IsRace(RACE_WYRM)
end
function s.materialfilter(c)
    return c:IsMonster() and c:IsAbleToGrave()
        and (c:IsLocation(LOCATION_HAND) or (c:IsLocation(LOCATION_MZONE) and c:IsFaceup()))
end
