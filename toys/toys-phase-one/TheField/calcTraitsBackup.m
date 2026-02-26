function[traits, atts] = calcTraits(traits,bNum,chnge,atts)

oldTraits = traits;
OK = 0;  % decide of change is koscher


bPart = bNum(2);
bProp = bNum(1);
bStrength = atts.strength(bPart);
trait = traits(bPart,bProp);

trait = trait + chnge;

%% Change Traits
OK = trait >= 0; % no negative traits

   bTraits = traits(bPart,:);
   bTraits(bProp) = trait;
   
   if bTraits(1)>0 & bTraits(2) == 0
       bTraits(2) = 1;
   end
   
   
   
   %% calculate strength (strength = area, mass = vol, 
   mass = bTraits(1); 
   L = bTraits(2)/10;
   if mass > 0 & L > 0 
   bRad = sqrt(mass/(L*pi)); % body part radius
   bCross = pi * bRad^2; %Cross sectional area
   bSurf = L * bCross + bCross; % Surface area 
   bStrength = bCross - bSurf * bTraits(3)/10; % subtract arbor
   bStrength = bStrength - bSurf * sum(bTraits(5:6)>0)/10; % subtract color scales
   bStrength = bStrength -  bTraits(4); % subtract venom
   bStrength = bStrength - bTraits (5); % subtract spines
   else 
       bStrength = 0;
   end
   if OK %% if everything is acceptable
        atts.strength(bPart) = bStrength;
        traits(bPart,:) = bTraits;
        if bProp == 1  % subtract points
            atts.traitPts = atts.traitPts - chnge;
        end
        totMass = sum(traits(:,1));
        
        
        %% figure speed
        limbSpeed = 2*(traits(:,2)/sin(pi/3));
        legSpeed = limbSpeed(atts.BP.walkingLegs);
        legStrength = atts.strength(atts.BP.walkingLegs);
        walkSpeed = min(legSpeed);
        fastLegs = find(legSpeed == max(legSpeed));
        if length(fastLegs)>1
            fastLegs = fastLegs(find( legStrength(fastLegs)==max(legStrength(fastLegs)) ,1));
        end
        runSpeed = legSpeed(fastLegs);
        rushSpeed = max(legSpeed) * 3;
        wingSpeed = limbSpeed(12:13);
        fastWing = find(wingSpeed == max(wingSpeed),1);
        flightSpeed = wingSpeed(fastWing);
        hoverSpeed = abs(wingSpeed(1)-wingSpeed(2));
        atts.speeds = [walkSpeed; runSpeed; rushSpeed; flightSpeed; hoverSpeed];
        
        %% figure stability
        walkStability = sum(legStrength)/totMass;
        runStability  = legStrength(fastLegs)/totMass;
        rushStability  = legStrength(fastLegs)/totMass;
        wingStrength = atts.strength(12:13);
        flightStability  = sum(wingStrength)/totMass;
        hoverStability = sum(wingStrength)/totMass;
        atts.stability = [walkStability  runStability  rushStability  flightStability  hoverStability ];
        
        %% figure Defense
        Armor = 
   end
   
    

end