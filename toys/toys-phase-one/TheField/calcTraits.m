function[bP atts sT] = calcTraits(bP, sT,atts ,bNum,chnge)

if nargin <3
    bNum = [1 1];
    chnge = 0;
end

oldTraits = bP.traits;
OK = 0;  % decide of change is koscher

%% Change Traits
bPart = bNum(2);
bProp = bNum(1);
bP.traits(bPart,bProp) = bP.traits(bPart,bProp) + chnge;
cost = ones(size(bP.traits,1),1);


OK = bP.traits(bPart,bProp) >= 0; % no negative bP.traits
if ~sum(intersect(bPart,bP.Allow)), OK = 0; end
%    
%    
%    if bTraits(1)>0 & bTraits(2) == 0
%        bTraits(2) = 1;
%    end
%    
   
   
   %% calculate strength (strength = area, mass = vol, 
   mass = bP.traits(:,1); 
   L = bP.traits(:,2);
   L = max(L,ones(length(L),1)*1);
   bRad = sqrt(mass./(L*pi)); % body part radius
   bCross = pi * bRad.^2; %Cross sectional area
   bSurf = L .* bCross + bCross; % Surface area 
   bStrength = bCross - bSurf .* bP.traits(:,3)/10; % subtract armor
   bStrength = bStrength - bSurf .* sum(bP.traits(:,5:6)>0,2)/10; % subtract color scales
   bStrength = bStrength -  bP.traits(:,4); % subtract venom
   bStrength = bStrength - bP.traits (:,8); % subtract spines
   
   if sum(bStrength<0), OK = 0; end %if anything went below zero
   
   if OK %% if everything is acceptable
        atts.strength = bStrength;

        totMass = sum(bP.traits(:,1));
                
        %% figure limb speed
        masses = max(bP.traits(:,1),1);
        limbDist = 2*(bP.traits(:,2)/sin(pi/3));
        limbRate = bStrength(9)./masses; % rate = thorax strength over mass 
        limbRate(1:3) = bStrength(8)./masses(1:3); % head limb rates
        limbRate(7) = bStrength(11)./masses(7); %sting rate
        limbSpeed = limbDist .* limbRate; % crude but...
        
        %% collect modifiable bP.traits
        armor = bP.traits(:,3) .* bSurf;
        
        %% figure Attack
        limbIDs = bP.attackLimbs;
        headLimbIDs = intersect([1:3], limbIDs);
        headNeck = sum(L([8 10]));
        range = L; range(headLimbIDs) = range(headLimbIDs) + headNeck;
        capture = atts.strength; 
        pierce = bP.traits(:,8);
        crush = atts.strength + (atts.strength .* pierce)/10;
        strike = mass .* limbSpeed + mass .* limbSpeed .* pierce;
        poison = bP.traits(:,4);
        attack = [range limbSpeed capture crush strike pierce poison];
        atts.attack = attack(limbIDs,:);
        
        %% adjust for type
        for i = 1: length(bP.typeString)  %% find all pinchers
            if strmatch(bP.typeString{i},'pinchers')
                crush(i) = crush(i) * 2;
                capture(i) = capture(i) * 2;
            end
        end
        
        switch bP.typeString{1}  % apply maxilla type
            case 'feeding' % increase feeding speed
        end
        
        switch bP.typeString{2} % apply mandible type
            case 'chewing'
                crush(2) = crush(2) * 3;
            case 'lance'
                pierce(2) = pierce(2) * 3;
            case 'fangs'
                pierce(2) = pierce(2) * 2;
                poison(2) = poison(2) * 3;
        end
        
        switch bP.typeString{4} % apply front leg type
            case 'walking'
                walkingLeg(1) = 1;
            case 'manipulators'
                capture(4) = capture(4) * 4;
                walkingLeg(1) = 0;
            case 'forcipules'
                pierce(4) = pierce(4) * 2;
                poison(4) = poison(4) * 3;
                crush(4) = crush(4) * 2;
                
        end
        
        switch bP.typeString{5} % apply middle leg number
            case 'one pair'
                walkingLeg(2) = 1;
            case 'two pair'
                walkingLeg(2) = 2;
            case 'ten pair'
                walkingLeg(2) = 10;
            case 'twenty pair'
                walkingLeg(2) = 20;
            case 'hundred pair'
                walkingLeg(2) = 100;
        end
            
        switch bP.typeString{6} % apply hind leg type
            case 'walking'
                walkingLeg(3) = 1;
                jump = 1;
            case 'running'
                walkingLeg(3) = 5;
                jump = 2;
            case 'jumping'
                walkingLeg(3) = 1;
                jump = 4;
        end
        
        switch bP.typeString{7} % apply stinger type
            case 'lance'
                pierce(7) = pierce(7) * 3;
                capture(7) = 0;
            case 'hook'                
                
        end
        
        switch bP.typeString{12} % apply front wing type
            case 'norm'
            case 'wing covers'
                limbSpeed(12) = 0;
                limbStrength(12) = .1;
                armor(13) = armor(13) + armor(12); %add to hind wings
                armor(11) = armor(11) + armor(12); %add to abdomen
                
        end
        
        switch bP.typeString{14} % apply antenna type
            case 'thread' % contact smell
            case 'feathered' % arosol smell
        end
        
        %% calculate speed
        
        legIDs = [4 5 6];
        useLegs = legIDs(walkingLeg>0);
        legSpeed = limbSpeed(legIDs);
        legStrength = atts.strength(legIDs);
        walkSpeed = min(legSpeed(walkingLeg>0));
        runSpeed = (legSpeed(1) * walkingLeg(1) + legSpeed(2) * walkingLeg(2) + legSpeed(3) * walkingLeg(3))/sum(walkingLeg);
        rushSpeed = runSpeed * 3;
        
        wingSpeed = limbSpeed(12:13);
        fastWing = find(wingSpeed == max(wingSpeed),1);
        flightSpeed = wingSpeed(fastWing);
        hoverSpeed = abs(wingSpeed(1)-wingSpeed(2));
        atts.speeds = [walkSpeed; runSpeed; rushSpeed; flightSpeed; hoverSpeed];
        
        %% figure stability
        walkStability = (legStrength(1) * walkingLeg(1) + legStrength(2) * walkingLeg(2) + legStrength(3) * (walkingLeg(3)>0))/sum(walkingLeg)/totMass * 100;
        runStability  = (legStrength(1) * walkingLeg(1) + legStrength(2) * walkingLeg(2) + legStrength(3) * walkingLeg(3))/sum(walkingLeg)/totMass * 100;
        rushStability  = runStability/2;
        wingStrength = atts.strength(12:13);
        flightStability  = sum(wingStrength)/totMass * 100;
        hoverStability = sum(wingStrength)/totMass * 100;
        atts.stability = [walkStability  runStability  rushStability  flightStability  hoverStability ];
        
         %% figure Defense
        meanArmor = sum(bSurf .* bP.traits(:,3))/sum(bSurf);
        dodge = (bP.brain * walkSpeed) /sum(bSurf);
        trunk = [ 8 9 10 11 12];  trunkSurf = sum(bSurf(trunk));
        riposte = sum((bSurf(trunk).* bP.traits(trunk,4))/trunkSurf) + sum(bP.traits(trunk,8)) + sum(((bSurf(trunk).* bP.traits(trunk,4))/trunkSurf) .* bP.traits(trunk,8));
        atts.defense = [meanArmor dodge riposte];
        
        
        %% reassign attributes
        attack = [range limbSpeed capture crush strike pierce poison];
        atts.attack = attack(limbIDs,:);
        atts.defense = [meanArmor dodge riposte];
        atts.stability = [walkStability  runStability  rushStability  flightStability  hoverStability ];
        atts.speeds = [walkSpeed; runSpeed; rushSpeed; flightSpeed; hoverSpeed];

            
            
        if bProp == 1  % subtract points
            sT.traitPts = sT.traitPts - chnge * cost(bPart);
        end
   else
       bP.traits = oldTraits;
   end
   
   
    

end