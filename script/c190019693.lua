-- Cronimus The God of Unified Time | Rush Duel
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_CANNOT_TO_HAND then slot=7
 elseif code==EFFECT_CANNOT_TO_DECK then slot=6
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019693,slot))
 return e
end
local REWIND_TURNS=1
local TRACKED_LOCATIONS=LOCATION_DECK|LOCATION_HAND|LOCATION_MZONE
    |LOCATION_SZONE|LOCATION_GRAVE|LOCATION_REMOVED|LOCATION_EXTRA

function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,true,190019691,190019692)
 local armor=Effect.CreateEffect(c)
 armor:SetType(EFFECT_TYPE_SINGLE)
 armor:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 armor:SetRange(LOCATION_MZONE)
 armor:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 armor:SetValue(1)
 c:RegisterEffect(packProtectionHint(armor))

 for _,code in ipairs({EFFECT_CANNOT_TO_HAND,EFFECT_CANNOT_TO_DECK}) do
  local guard=armor:Clone()
  guard:SetCode(code)
  guard:SetValue(function(e,tc,rp,r,re)
   return (r&REASON_EFFECT)~=0 and re~=nil and re:GetHandlerPlayer()~=tc:GetControler()
  end)
  c:RegisterEffect(packProtectionHint(guard))
 end
    if not s.global_check then
        s.global_check=true
        s.history={}
        local ge=Effect.GlobalEffect()
        ge:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
        ge:SetCode(EVENT_PHASE_START+PHASE_DRAW)
        ge:SetOperation(s.remember_turn_start)
        Duel.RegisterEffect(ge,0)
    end
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_DUEL)
 e:SetCost(s.cost)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.temp(c,source,code,value)
 local ef=Effect.CreateEffect(source)
 ef:SetType(EFFECT_TYPE_SINGLE)
 ef:SetCode(code)
 if value~=nil then ef:SetValue(value) end
 ef:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(packProtectionHint(ef))
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.CheckLPCost(tp,3000) and s.get_rewind_snapshot()~=nil end
 Duel.PayLPCost(tp,3000)
end
function s.hand(tc,e,tp) return tc:IsMonster() and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) end
-- Save both players' LP and physical card positions once per turn.
-- A retained Group prevents the saved Card references from expiring.
function s.remember_turn_start(e,tp,eg,ep,ev,re,r,rp)
    local turn=Duel.GetTurnCount()
    local history=s.history
    if #history>0 and history[#history].turn==turn then return end

    local g=Duel.GetFieldGroup(0,TRACKED_LOCATIONS,TRACKED_LOCATIONS)
    g:KeepAlive()
    local snap={
        turn=turn,
        lp={[0]=Duel.GetLP(0),[1]=Duel.GetLP(1)},
        group=g,
        cards={}
    }
    for tc in aux.Next(g) do
        snap.cards[#snap.cards+1]={
            card=tc,
            location=tc:GetLocation(),
            player=tc:GetControler(),
            owner=tc:GetOwner(),
            sequence=tc:GetSequence(),
            position=tc:GetPosition()
        }
    end
    history[#history+1]=snap

    -- Current turn plus the previous turn start.
    while #history>REWIND_TURNS+1 do
        local old=table.remove(history,1)
        old.group:DeleteGroup()
    end
end

-- Only a snapshot exactly one turn earlier is acceptable.
function s.get_rewind_snapshot()
    local wanted=Duel.GetTurnCount()-REWIND_TURNS
    if wanted<1 then return nil end
    for i=#s.history,1,-1 do
        if s.history[i].turn==wanted then
            return s.history[i]
        end
    end
    return nil
end

local function restore_nonfield_record(v)
    local tc=v.card
    local loc=v.location
    local p=v.player
    if loc==LOCATION_GRAVE then
        if not tc:IsLocation(LOCATION_GRAVE) then
            Duel.SendtoGrave(tc,REASON_RULE,p)
        end
    elseif loc==LOCATION_HAND then
        if not tc:IsLocation(LOCATION_HAND) or tc:GetControler()~=p then
            Duel.SendtoHand(tc,p,REASON_RULE)
        end
    elseif loc==LOCATION_REMOVED then
        if not tc:IsLocation(LOCATION_REMOVED) then
            Duel.Remove(tc,v.position,REASON_RULE,p)
        end
    elseif loc==LOCATION_EXTRA then
        if not tc:IsLocation(LOCATION_EXTRA) then
            Duel.SendtoDeck(tc,v.owner,SEQ_DECKBOTTOM,REASON_RULE)
        end
    end
end

local function restore_field_record(v,tp)
    local tc=v.card
    if v.location==LOCATION_MZONE then
        -- The exact recorded zone is requested, without replaying a summon.
        Duel.MoveToField(tc,tp,v.player,LOCATION_MZONE,v.position,true,1<<v.sequence)
    elseif v.location==LOCATION_SZONE then
        if v.sequence==5 and tc:IsType(TYPE_FIELD) then
            Duel.MoveToField(tc,tp,v.player,LOCATION_FZONE,v.position,true)
        else
            Duel.MoveToField(tc,tp,v.player,LOCATION_SZONE,v.position,true,1<<v.sequence)
        end
    end
end

function s.operation(e,tp,eg,ep,ev,re,r,rp)
    local snap=s.get_rewind_snapshot()
    if not snap then return end
    local c=e:GetHandler()
    Duel.DisableShuffleCheck()

    -- Remove current field cards and Main Deck contents so their saved
    -- positions can be reconstructed. These movements are not invisible:
    -- they can still trigger effects and may fail under engine rules.
    local field=Duel.GetFieldGroup(0,LOCATION_ONFIELD,LOCATION_ONFIELD)
    if #field>0 then
        Duel.SendtoGrave(field,REASON_RULE)
    end
    local decks=Duel.GetFieldGroup(0,LOCATION_DECK,LOCATION_DECK)
    if #decks>0 then
        Duel.SendtoGrave(decks,REASON_RULE)
    end

    -- Recreate hand, Graveyard, banished and Extra Deck membership.
    for _,v in ipairs(snap.cards) do
        restore_nonfield_record(v)
    end

    -- Reconstruct each Main Deck in recorded sequence (indices increase
    -- from the bottom). Sending top-first to the bottom keeps the order.
    for p=0,1 do
        local old_deck={}
        for _,v in ipairs(snap.cards) do
            if v.location==LOCATION_DECK and v.player==p then
                old_deck[#old_deck+1]=v
            end
        end
        table.sort(old_deck,function(a,b) return a.sequence>b.sequence end)
        for _,v in ipairs(old_deck) do
            Duel.SendtoDeck(v.card,p,SEQ_DECKBOTTOM,REASON_RULE)
        end
    end

    -- Return field cards to their recorded zones and positions.
    for _,v in ipairs(snap.cards) do
        if v.location==LOCATION_MZONE then
            restore_field_record(v,tp)
        end
    end
    for _,v in ipairs(snap.cards) do
        if v.location==LOCATION_SZONE then
            restore_field_record(v,tp)
        end
    end


 Duel.SetLP(1-tp,snap.lp[1-tp])
 Duel.SetLP(tp,math.max(0,snap.lp[tp]-3000))
 if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.hand,tp,LOCATION_HAND,0,1,nil,e,tp)
  and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local tc=Duel.SelectMatchingCard(tp,s.hand,tp,LOCATION_HAND,0,1,1,nil,e,tp):GetFirst()
  if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
   s.temp(tc,c,EFFECT_UPDATE_ATTACK,4000)
  end
 end
 local h=Effect.CreateEffect(c)
 h:SetType(EFFECT_TYPE_FIELD)
 h:SetCode(EFFECT_CHANGE_BATTLE_DAMAGE)
 h:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 h:SetTargetRange(0,1)
 h:SetValue(HALF_DAMAGE)
 h:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(h,tp)
end
