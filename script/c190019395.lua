-- Authority of War
-- Custom Rush Duel: automatic once-per-Duel recovery at 0 LP.
local s,id=GetID()
local AVAILABLE=LOCATION_DECK+LOCATION_HAND+LOCATION_SZONE+LOCATION_GRAVE

function s.initial_effect(c)
    -- A global watcher is necessary so the card can work from hidden zones.
    -- One set per duel, not one set per physical copy.
    if s.registered then return end
    s.registered=true
    s.resolving={}
    for p=0,1 do
        local player=p
        local e1=Effect.GlobalEffect()
        e1:SetType(EFFECT_TYPE_FIELD)
        e1:SetCode(EFFECT_CANNOT_LOSE_LP)
        e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CANNOT_DISABLE)
        e1:SetTargetRange(1,0)
        e1:SetCondition(function(e) return s.protected(player) end)
        Duel.RegisterEffect(e1,player)

        -- Damage and LP payment provide immediate detection; ADJUST covers
        -- direct LP changes and any other changes caught by the engine.
        local e2=Effect.GlobalEffect()
        e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
        e2:SetCode(EVENT_DAMAGE)
        e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
        e2:SetCondition(function(e,tp,eg,ep,ev,re,r,rp)
            return ep==player and s.ready(player)
        end)
        e2:SetOperation(function(e) s.revive(player) end)
        Duel.RegisterEffect(e2,player)
        local e3=e2:Clone()
        e3:SetCode(EVENT_PAY_LPCOST)
        Duel.RegisterEffect(e3,player)
        local e4=e2:Clone()
        e4:SetCode(EVENT_ADJUST)
        e4:SetCondition(function(e) return s.ready(player) end)
        Duel.RegisterEffect(e4,player)
    end
    -- No EFFECT_TYPE_ACTIVATE: this is not a manually activated Spell.
end

function s.filter(c)
    return c:GetOriginalCode()==id
end
function s.find(tp)
    return Duel.GetMatchingGroup(s.filter,tp,AVAILABLE,0,nil):GetFirst()
end
function s.protected(tp)
    return s.resolving[tp] or (Duel.GetFlagEffect(tp,id)==0 and s.find(tp)~=nil)
end
function s.ready(tp)
    return not s.resolving[tp] and Duel.GetFlagEffect(tp,id)==0
        and Duel.GetLP(tp)<=0 and s.find(tp)~=nil
end
function s.revive(tp)
    if not s.ready(tp) then return end
    local tc=s.find(tp)
    -- Set the permanent per-player flag before any operation can re-enter.
    s.resolving[tp]=true
    Duel.RegisterFlagEffect(tp,id,0,0,1)
    Duel.Hint(HINT_CARD,0,id)
    if Duel.GetLP(tp)<0 then Duel.SetLP(tp,0) end
    Duel.Recover(tp,2500,REASON_EFFECT)
    -- Consume the Spell as usual, unless it is already in the Graveyard.
    if not tc:IsLocation(LOCATION_GRAVE) then
        Duel.SendtoGrave(tc,REASON_EFFECT)
    end
    s.resolving[tp]=nil
end
