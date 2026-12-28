local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_IMMUNE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019717,slot))
 return e
end
local SET=0x135
function s.initial_effect(c)
c:EnableReviveLimit()
Link.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsRace,RACE_CYBERSE),2,3,function(g) return g:IsExists(Card.IsSetCard,1,nil,SET) end)
local e1=Effect.CreateEffect(c)
e1:SetType(EFFECT_TYPE_SINGLE)
e1:SetCode(EFFECT_IMMUNE_EFFECT)
e1:SetValue(s.imm)
c:RegisterEffect(packProtectionHint(e1))
local e2=Effect.CreateEffect(c)
e2:SetType(EFFECT_TYPE_SINGLE)
e2:SetCode(EFFECT_UPDATE_ATTACK)
e2:SetValue(s.atk)
c:RegisterEffect(e2)
s.install_link_credit()
local e4=Effect.CreateEffect(c)
e4:SetType(EFFECT_TYPE_QUICK_O)
e4:SetDescription(aux.Stringid(id,9))
e4:SetCode(EVENT_FREE_CHAIN)
e4:SetRange(LOCATION_MZONE)
e4:SetCountLimit(1,{id,4})
e4:SetCost(s.cost)
e4:SetTarget(s.desttg)
e4:SetOperation(s.destop)
c:RegisterEffect(e4)

end
function s.imm(e,re) local rc=re:GetOwner() return re:IsActiveType(TYPE_MONSTER) and rc:GetAttack()<e:GetHandler():GetAttack() end
function s.atk(e,c) local a=0 for tc in aux.Next(c:GetLinkedGroup()) do if tc:IsFaceup() then a=a|tc:GetAttribute() end end return 500*s.bits(a) end
function s.bits(a) local n=0 while a>0 do n=n+(a&1) a=a>>1 end return n end
function s.cf(c) return c:IsRace(RACE_CYBERSE) and c:IsMonster() and c:IsAbleToRemoveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,1,nil) end local g=Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,1,1,nil) Duel.Remove(g,POS_FACEUP,REASON_COST) end
function s.desttg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end end
function s.destop(e,tp) local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil) Duel.Destroy(g,REASON_EFFECT) end

-- CP05: alternate material credit. The standard engine has no
-- EFFECT_LINK_MATERIAL constant. Keep the ordinary Link checks, including
-- zone availability, material filters and required physical material count.
function s.install_link_credit()
    if not Link or Link.CP05CreditInstalled then return end
    if type(Link.CheckGoal)~="function" or type(Link.GetLinkCount)~="function" then return end
    local original_goal=Link.CheckGoal
    Link.CheckGoal=function(tp,sg,lc,...)
        if not lc or not lc:IsSetCard(0x135) then
            return original_goal(tp,sg,lc,...)
        end
        local special={}
        for tc in aux.Next(sg) do
            if tc:IsFaceup() and tc:IsLocation(LOCATION_MZONE) and not tc:IsDisabled() then
                if tc:IsCode(190019714) then
                    special[#special+1]={tc,2}
                elseif tc:IsCode(190019717) then
                    special[#special+1]={tc,4}
                end
            end
        end
        if #special==0 then return original_goal(tp,sg,lc,...) end
        -- Try both normal and alternate credit for every eligible card.
        local args=table.pack(...)
        local normal_count=Link.GetLinkCount
        local chosen={}
        local function evaluate()
            Link.GetLinkCount=function(tc,...)
                for i,v in ipairs(special) do
                    if chosen[i] and tc==v[1] then return 1+v[2]*0x10000 end
                end
                return normal_count(tc,...)
            end
            local ok,result=pcall(original_goal,tp,sg,lc,table.unpack(args,1,args.n))
            Link.GetLinkCount=normal_count
            if not ok then error(result,0) end
            return result
        end
        local function try(i)
            if i>#special then return evaluate() end
            chosen[i]=false
            if try(i+1) then return true end
            chosen[i]=true
            return try(i+1)
        end
        return try(1)
    end
    Link.CP05CreditInstalled=true
end
