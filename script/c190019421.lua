-- Crimson Nova Transcendent Servitor of Infinity (190019421)
-- DARK / Fiend / Level 11 / Fusion / 4500 ATK / 3500 DEF
-- Fusion Materials: Crimson Nova Servitor of Infinity + Infinity Seed
--                   + Infinity Servitor Indiora.
-- Continuous: Cannot be destroyed by battle or the opponent's card effects;
-- opponent cannot activate Trap Cards when this card declares an attack.
-- [REQUIREMENT] None.
-- [EFFECT] +1000 ATK until end of turn; can attack each opposing monster once.
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_INDESTRUCTABLE_BATTLE then slot=7
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019421,slot))
 return e
end
local CRIMSON_NOVA=190019416
local INFINITY_SEED=190019412
local INDIORA=190019415
s.listed_names={CRIMSON_NOVA,INFINITY_SEED,INDIORA}
function s.initial_effect(c)
    c:EnableReviveLimit()
    Fusion.AddProcMix(c,false,true,CRIMSON_NOVA,INFINITY_SEED,INDIORA)
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
    e1:SetValue(1)
    c:RegisterEffect(packProtectionHint(e1))
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_SINGLE)
    e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
    e2:SetValue(function(e,re,rp) return rp==1-e:GetHandlerPlayer() end)
    c:RegisterEffect(packProtectionHint(e2))
    -- Disallow activation of opposing Traps during this monster's attack.
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_FIELD)
    e3:SetCode(EFFECT_CANNOT_ACTIVATE)
    e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e3:SetRange(LOCATION_MZONE)
    e3:SetTargetRange(0,1)
    e3:SetCondition(s.trapcon)
    e3:SetValue(s.traplimit)
    c:RegisterEffect(e3)
    local e4=Effect.CreateEffect(c)
    e4:SetCategory(CATEGORY_ATKCHANGE)
    e4:SetType(EFFECT_TYPE_IGNITION)
    e4:SetDescription(aux.Stringid(id,9))
    e4:SetRange(LOCATION_MZONE)
    e4:SetCountLimit(1)
    e4:SetOperation(s.operation)
    c:RegisterEffect(e4)
end
function s.trapcon(e,tp)
    return Duel.GetAttacker()==e:GetHandler() and Duel.GetCurrentPhase()==PHASE_BATTLE_STEP
end
function s.traplimit(e,re,tp) return re:IsActiveType(TYPE_TRAP) end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_UPDATE_ATTACK)
    e1:SetValue(1000)
    e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
    c:RegisterEffect(e1)
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_SINGLE)
    e2:SetCode(EFFECT_ATTACK_ALL)
    e2:SetValue(1)
    e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
    c:RegisterEffect(e2)
end
