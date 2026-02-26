%{
world consists of fields and things (things are too complicated
to be represented as fields). In general, every thing generates both an
exclusion field and a ID field.

% a type of thing is defined as a structure with a certain set of
information associated with it
%}
clear all


%% Variables
waterLevel = .03;

mossLightAbsorbsion = .1;
growRate = .1;
e2spread = 10; %moss energy to invade adjacent pixel
w2spread = 10;
eMaxMoss = 20;
wMaxMoss = 30;
mossLim= 5;
sporeSuccess = .1;

grassLightAbsorbsion = .3;
eMaxGrass = 100;
wMaxGrass = 10;
grassLim = 15;
seedNum = 5;
grassMassTransfer = .1;
e2spreadGrass = 10;
w2spreadGrass = 10;

fullBelly = 10; %taprs are full
carbonReplicateThreshold = 100;
e2replicate = 100;
turnFreq = .1;
e2move = 1; %tapr energy to move to new pixel
eMaxTapr = 200;


%% Presets
colormap gray(256)
fsize = 150;
field = zeros(fsize, fsize);
ifield = field;
wfield = field;
mist = field;
wet = field;
sun = field + 1;
carbonfield = field+50;
mossEnergy = field;
mossWater = field;
grassEnergy = field;
grassWater = field;
seeds = field;
lightfield = field + 10;
allCarbon = sum(carbonfield(:));

%% dirt
dirt = zeros(fsize,fsize)+.5;
ksize = [11 10 10  10 3];
mid = [round(fsize/2-fsize/3) round(fsize/2+fsize/3)];
for w = 1:length(ksize)
    rdirt = rand(fsize,fsize);
    wkern = gaus3d([50 50 1],ksize(w));
    rdirt = fastCon(rdirt,wkern);
    sampDirt = rdirt(mid(1):mid(2),mid(1):mid(2));
    
    rdirt = rdirt/std(sampDirt(:));
    dirt = dirt+rdirt/length(ksize);
    
    %image(dirt*5),pause(.1)
end
dirt = max(dirt(:))-dirt;
range = dirt(mid(1):mid(2),mid(1):mid(2));
dirt = dirt/max(range(:));

%% water
sortDirt  = sort(dirt(:),'ascend');
water = dirt;
water = water <= sortDirt(round(length(sortDirt) * waterLevel));
walls = dirt >= sortDirt(round(length(sortDirt) * .9));
%image(water*1000)

wet = 1 - dirt;
wet(wet<0) = 0;
wet(wet>1) = 1;
wkern = gaus3d([30 30 1],8);
mist = fastCon(water, wkern);

 
%% Surface
surface = dirt;

surface(walls>0) = 0;  %blocked
surface(walls==0) = 1; %dirt
surface(water>0) = 2; % water
allDirt = find(surface ==1);

%% moss
moss = (rand(fsize,fsize)<.01) .* (surface == 1);
grass = (rand(fsize,fsize)<.01) .* (surface == 1);

%% Color
dirtCol = [40 20 10];
waterCol = [10 20 60];
taprCol = [150 150 150];
mossCol = [1 20 5 ];
grassCol = [6 8 2];
wormCol = [150 100 150];
testCol(1,1,:) = waterCol

%image(uint8(testCol*200))

dD = dirt+.3;
color = cat(3,dD*dirtCol(1), dD*dirtCol(2),dD*dirtCol(3));

for c = 1:3
    temp = color(:,:,c);
    temp(water) = temp(water) + waterCol(c);
    temp(walls) = temp(walls)/dirtCol(c);
    color(:,:,c) = temp;
end

%image(uint8(color))

%% make tapr

[y x] = find(surface==1);
types = {'worm','isop'};
for m = 1:20
    targ = fix(rand * length(y))+1;
    tapr(m).x = y(targ);
    tapr(m).y = x(targ);
    tapr(m).lasttap = fix(rand*8)+1;
    tapr(m).moss = 10; %no moss
    tapr(m).type = pick(types);
    tapr(m).carbon = fullBelly;
    tapr(m).energy = 100;
end

ifield = zeros(fsize);



%%
tapy = [ -1 -1 -1  0  1  1  1  0];
tapx = [ -1  0  1  1  1  0 -1 -1];

while 1
    
    light = (sun+dirt)/2;
    carbonBalance = (sum(carbonfield(:))+sum(moss(:)))/allCarbon
    meanEnergy = mean([tapr.energy])
    meanWater = mean(mossWater(moss>0))
    pause(.01)
    
    %% grow moss
    mossEnergy = mossEnergy + moss * light * mossLightAbsorbsion;
    limitMossEnergy = moss * eMaxMoss;
    mossEnergy(mossEnergy > limitMossEnergy) = limitMossEnergy(mossEnergy > limitMossEnergy);
    
    mossWater = mossWater + moss * mist + moss * wet;
    limitMossWater = moss * wMaxMoss;
    mossWater(mossWater> limitMossWater) = limitMossWater(mossWater>limitMossWater);
    
    threshfield = ones(fsize)*100;
    cangrow = (moss>0) & (moss<mossLim) & (mossEnergy > e2spread) & (mossWater > w2spread);
    growthPot = min(cat(3,carbonfield,threshfield,wet),[],3);
    grow = (growthPot/1 > rand(fsize)) & cangrow;
    moss(grow) = moss(grow)+growRate;
    carbonfield(grow) = carbonfield(grow)-growRate;
    mossEnergy(grow) = mossEnergy(grow) - e2spread;
    mossWater(grow) = mossWater(grow) - w2spread;
    
    
    %% grow grass
    grassEnergy = grassEnergy + grass *light* grassLightAbsorbsion;
    limitGrassEnergy = grass * eMaxGrass;
    grassEnergy(grassEnergy > limitGrassEnergy) = limitGrassEnergy(grassEnergy > limitGrassEnergy);
   
    grassWater = grassWater + grass * wet + grass * mist;
    limitGrassWater = grass * wMaxGrass;
    grassWater(grassWater> limitGrassWater) = limitGrassWater(grassWater>limitGrassWater);
    
    threshfield = ones(fsize)*100;
    cangrow = (grass>0) & (grass<grassLim) & (grassEnergy > e2spreadGrass) & (grassWater > w2spreadGrass);
    growthPot = min(cat(3,carbonfield,threshfield,wet),[],3);
    grow = (growthPot/1 > rand(fsize)) & cangrow;
    grass(grow) = grass(grow)+growRate;
    carbonfield(grow) = carbonfield(grow)-growRate;
    grassEnergy(grow) = grassEnergy(grow) - e2spreadGrass;
    mossWater(grow) = mossWater(grow) - w2spreadGrass;
    
    %% prune moss
    [mossy mossx] = find(moss >(mossLim - 1));
    killm = rand(length(mossy),1)< .1;
    killind = sub2ind(size(moss),mossy(killm),mossx(killm));
    moss(killind) = moss(killind)-1;
    carbonfield(killind) = carbonfield(killind) + 1;
    mossEnergy(killind) = mossEnergy(killind) - 1;
    
       %% prune grass
%     [grassy grassx] = find(grass >(grassLim - 1));
%     killm = rand(length(grassy),1)< .1;
%     killind = sub2ind(size(grass),grassy(killm),grassx(killm));
%     grass(killind) = grass(killind)-1;
%     carbonfield(killind) = carbonfield(killind) + 1;
%     grassEnergy(killind) = grassEnergy(killind) - 1;
%     
    
    %% spread moss
    canSpread = (moss >(mossLim - 1)) & (mossEnergy > e2spread);
    [mossy mossx] = find(canSpread);
    usem = find(rand(length(mossy),1)< .1);
    
    for m = 1:length(usem)
        feely = round(tapy + mossy(usem(m)));
        feelx = round(tapx + mossx(usem(m)));
        tapi = sub2ind(size(dirt),feely,feelx);
        tapsurf = surface(tapi);
        tapmoss = moss(tapi);
        ok = find((tapsurf == 1) & ( tapmoss < 1 ));
        
        if length(ok)>0
            
            dtarg = ok(fix(rand*length(ok))+1);
            moss(feely(dtarg), feelx(dtarg)) = moss(feely(dtarg), feelx(dtarg))+1;
            moss(mossy(usem(m)),mossx(usem(m))) = moss(mossy(usem(m)),mossx(usem(m)))-1;
            mossEnergy(mossy(usem(m)),mossx(usem(m))) = mossEnergy(mossy(usem(m)),mossx(usem(m))) - e2spread;
        else %release spore
            mossEnergy(mossy(usem(m)),mossx(usem(m))) = mossEnergy(mossy(usem(m)),mossx(usem(m))) - e2spread ;
            moss(mossy(usem(m)),mossx(usem(m))) = moss(mossy(usem(m)),mossx(usem(m)))-1;
            
            sporeID = pick(allDirt); %landing site
            if rand < sporeSuccess
                moss(sporeID) = moss(sporeID) + .5;
                carbonfield(sporeID) = carbonfield(sporeID) + .5;
                
            else
                carbonfield(sporeID) = carbonfield(sporeID) + 1;
            end
        end
    end
    
    %% spread grass
    gKern = gaus3d([60 60 1],10);
    
    canSpread = (grass >(grassLim - 1)) & (grassEnergy > e2spreadGrass);
    [grassy grassx] = find(canSpread);
    useg = find(rand(length(grassy),1)< .1);
    for g = 1: length(useg);
        y = grassy(useg(g));
        x = grassx(useg(g));
        carbonfield(y,x) = carbonfield(y,x)+ grass(y,x) - seedNum;
        grass(y,x) = 0;
        seedIDs = pick(allDirt,seedNum);
        seeds(seedIDs) = seeds(seedIDs) +1;
    end
    carbonfield = carbonfield + seeds .* (moss > 0);
    grass = grass + seeds .* (moss <= 0);
    seeds = seeds * 0;
    
    %% run tapr
    ifield = ifield * .2;
    
    wfield = wfield * .9;
    for m = 1: length(tapr)
        if tapr(m).energy > 0
            mossHere = moss(tapr(m).y,tapr(m).x);
            if (tapr(m).carbon > carbonReplicateThreshold) & (tapr(m).energy > e2replicate);
                tapr(m).energy = tapr(m).energy - e2replicate/3;
                tapr(m).energy = tapr(m).energy/2;
                newID = length(tapr)+1
                tapr(m).carbon = tapr(m).carbon/2;
                tapr(newID) = tapr(m);
                
            elseif tapr(m).moss > fullBelly
                tapr(m).moss = tapr(m).moss - fullBelly;
                carbonfield(tapr(m).y,tapr(m).x) = ...
                    carbonfield(tapr(m).y,tapr(m).x) +fullBelly/2;
                tapr(m).carbon = tapr(m).carbon + fullBelly/2;
            elseif mossHere>0 %eat
                eat = min(mossHere,1);
                eatEnergy = eat/mossHere * mossEnergy(tapr(m).y,tapr(m).x);
                tapr(m).energy =min(eMaxTapr, tapr(m).energy + eatEnergy * .1);
                mossEnergy(tapr(m).y,tapr(m).x) =  mossEnergy(tapr(m).y,tapr(m).x) - eatEnergy;
                moss(tapr(m).y,tapr(m).x) = mossHere - eat;
                tapr(m).moss = tapr(m).moss + eat;
            else
                feely = round(tapy + tapr(m).y);
                feelx = round(tapx + tapr(m).x);
                tapi = sub2ind(size(dirt),feely,feelx);
                tapsurf = surface(tapi);
                ok = find(tapsurf == 1);
                
                if length(ok)>0
                    tapmoss = moss(tapi)+rand(1,length(tapi));
                    maxMoss = max(tapmoss);
                    if maxMoss<1
                        mtarg = tapr(m).lasttap;
                        if ~ismember(ok,mtarg)
                            mtarg = ok(fix(rand*length(ok))+1);
                        end
                    else %found moss
                        mtarg = find(tapmoss == maxMoss,1);
                    end %moss or not
                    tapr(m).y = feely(mtarg);
                    tapr(m).x = feelx(mtarg);
                    tapr(m).lasttap = mtarg;
                    tapr(m).energy = tapr(m).energy - e2move;
                end %% if there is a place to move
                
                
            end % if eating or not
            
            %% paint fields
            if strcmp(tapr(m).type,'worm')
                wfield(tapr(m).y,tapr(m).x) = 1;
            elseif strcmp(tapr(m).type,'isop')
                ifield(tapr(m).y,tapr(m).x) = 1;
            end
            
            if rand < turnFreq
                tapr(m).lasttap = mod(tapr(m).lasttap + round(rand)*2-2,8)+1 ;
            end
        else %if it has no energy
            carbonfield(tapr(m).y,tapr(m).x) =  carbonfield(tapr(m).y,tapr(m).x) + ...
                tapr(m).carbon + tapr(m).moss;
            tapr(m).carbon  = 0;
            tapr(m).moss = 0;
            
        end
    end % run all taprods
    
    %% constrain moss
    moss(moss>mossLim) = mossLim;
    moss(moss<0) = 0;
    
    %% display
    showcolor = uint8(color);
    for c = 1:3
        tempcol = color(:,:,c);
        tempcol = tempcol + moss * mossCol(c);
        tempcol = tempcol + grass * grassCol(c);
        tempcol(wfield>.5) = wfield(wfield>.5) * wormCol(c);
        tempcol(ifield>.01) = ifield(ifield>.01) * taprCol(c);
        showcolor(:,:,c) = tempcol;
    end
    image(uint8(showcolor(15:end-15,15:end-15,:)))
    pause(.1)
    
    
    
end



